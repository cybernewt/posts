#!/usr/bin/env cabal
{- cabal:
build-depends:
    base >=4.18 && <5,
    HsYAML,
    bytestring,
    containers,
    directory,
    filepath,
    regex-tdfa,
    text,
    time
default-language: GHC2021
ghc-options: -Wall
-}
{- project:
-- Fixes which Hackage packages the libraries above can resolve to, so a later release of one of them cannot
-- change what this script builds against, or force a rebuild in CI. Move the date forward to update them.
index-state: 2026-12-10T16:32:52Z
-}
{-# LANGUAGE OverloadedStrings #-}

-- Checks every post in content/ against schema/post.schema.json, plus the rules a schema cannot express.
--
--   cabal run scripts/check.hs            check the posts (run from the repository root)
--   cabal run scripts/check.hs -- --test  run this checker's own tests
--
-- Exits 1 when a post has a problem. Inside GitHub Actions each problem is also an annotation on its file.
--
-- The schema file is the single source of truth. The checker reads it and applies the JSON Schema keywords it
-- uses (see `known` below) and refuses to run if the schema ever uses one it does not understand, rather
-- than quietly checking less.

module Main (main) where

import Control.Exception (IOException, try)
import Control.Monad (forM, unless)
import qualified Data.ByteString as BS
import qualified Data.ByteString.Lazy as BL
import Data.Char (isAsciiLower, isDigit, isSpace)
import Data.Foldable (toList)
import Data.List (isPrefixOf, nub, sort)
import qualified Data.Map.Strict as KM
import Data.Maybe (isJust)
import Data.Text (Text)
import qualified Data.Text as T
import qualified Data.Text.Encoding as TE
import qualified Data.Text.IO as TIO
import Data.Time.Calendar (fromGregorianValid)
import qualified Data.YAML as Y
import System.Directory (doesDirectoryExist, doesFileExist, listDirectory)
import System.Environment (getArgs, lookupEnv)
import System.Exit (ExitCode (..), exitWith)
import System.FilePath ((</>))
import System.IO (hPutStrLn, hSetEncoding, stderr, stdout, utf8)
import Text.Read (readMaybe)
import Text.Regex.TDFA ((=~))

-- | A problem with one post, written for the person who has to fix it.
type Problem = Text

-- | What sits in content/: a loose file, or a folder with the bytes of its index.md (if it has one).
data Entry = Loose | Folder (Maybe BS.ByteString)

-- | The plain data both the schema and a post's frontmatter are read into. It has the shape of JSON.
data Value = Object Object | Array [Value] | String Text | Number Double | Bool Bool | Null
  deriving (Eq, Show)

type Object = KM.Map Text Value

-- | Reads YAML into a 'Value'. JSON is YAML, so this reads the schema file as well. Dates such as 2026-12-01
-- stay text (YAML 1.2), and words like yes and no are text, not booleans.
parseYaml :: BS.ByteString -> Either Text Value
parseYaml bytes = case Y.decodeNode (BL.fromStrict bytes) of
  Left (pos, message) -> Left (T.pack ("line " ++ show (Y.posLine pos) ++ ": " ++ message))
  Right [] -> Right Null
  Right [Y.Doc node] -> convert node
  Right _ -> Left "there is more than one YAML document"
  where
    convert :: Y.Node loc -> Either Text Value
    convert (Y.Scalar _ scalar) = Right $ case scalar of
      Y.SNull -> Null
      Y.SBool b -> Bool b
      Y.SInt n -> Number (fromInteger n)
      Y.SFloat d -> Number d
      Y.SStr t -> String t
      Y.SUnknown _ t -> String t
    convert (Y.Sequence _ _ nodes) = Array <$> traverse convert nodes
    convert (Y.Mapping _ _ pairs) = Object . KM.fromList <$> traverse entry (KM.toList pairs)
    convert (Y.Anchor _ _ node) = convert node
    entry (Y.Scalar _ (Y.SStr key), node) = (,) key <$> convert node
    entry _ = Left "every key must be plain text"

-- ---------------------------------------------------------------------------------------------------------
-- Checking one post

-- | The problems with one post. An empty list means the post is fine.
checkPost :: Object -> Text -> Text -> [Problem]
checkPost schema slug markdown =
  [ "The folder name \"" <> slug <> "\" must be lowercase words joined by hyphens, like \"patch-tuesday-recap\"."
  | not (isSlug slug)
  ]
    ++ case splitFrontmatter markdown of
      Nothing -> ["The file must start with a frontmatter block between two \"---\" lines."]
      Just (front, body) -> case parseYaml (TE.encodeUtf8 front) of
        Left err -> ["The frontmatter is not valid YAML: " <> firstLine err]
        Right (Object fields) ->
          validateFields fields
            ++ ["The post has no text after the frontmatter." | T.all isBlank body]
        Right _ -> ["The frontmatter must be a list of \"key: value\" lines."]
  where
    validateFields fields = case validate schema [] (Object fields) of
      [] -> [ "\"date\" is " <> d <> ", which is not a real calendar date."
            | Just (String d) <- [KM.lookup "date" fields], not (isRealDate d) ]
      problems -> problems
    firstLine = T.takeWhile (/= '\n')
    isBlank c = isSpace c || c == '\xFEFF'

-- | Folder names double as URLs, so keep them boring: lowercase words joined by single hyphens.
isSlug :: Text -> Bool
isSlug = all (\word -> not (T.null word) && T.all isSlugChar word) . T.splitOn "-"
  where
    isSlugChar c = isAsciiLower c || isDigit c

-- | Splits a post into the text between its two "---" lines and everything after them.
splitFrontmatter :: Text -> Maybe (Text, Text)
splitFrontmatter markdown = do
  (opening : rest) <- Just (map (T.dropWhileEnd (== '\r')) (T.lines (dropBom markdown)))
  if isFence opening then Just () else Nothing
  let (front, remaining) = break isFence rest
  (_ : body) <- Just remaining
  Just (T.unlines front, T.unlines body)
  where
    dropBom t = maybe t id (T.stripPrefix "\xFEFF" t)
    isFence line = "---" `T.isPrefixOf` line && T.all (`elem` [' ', '\t']) (T.drop 3 line)

isRealDate :: Text -> Bool
isRealDate text = case T.splitOn "-" text of
  [y, m, d] | Just y' <- num y, Just m' <- num m, Just d' <- num d -> isJust (fromGregorianValid y' m' d')
  _ -> False
  where
    num :: Read a => Text -> Maybe a
    num = readMaybe . T.unpack

-- ---------------------------------------------------------------------------------------------------------
-- The schema

-- | The JSON Schema keywords this checker applies. Anything else in the schema is refused up front.
known :: [Text]
known =
  [ "$schema", "title", "description", "default"
  , "type", "required", "properties", "additionalProperties"
  , "minLength", "maxLength", "pattern"
  , "minItems", "maxItems", "uniqueItems", "items"
  ]

-- | Keywords in a schema that the checker would silently skip.
unsupported :: Value -> [Text]
unsupported (Object o) =
  [k | k <- KM.keys o, k `notElem` known]
    ++ ["additionalProperties (only false is understood)" | Just (Object _) <- [KM.lookup "additionalProperties" o]]
    ++ ["pattern " <> p | Just (String p) <- [KM.lookup "pattern" o], untranslatable p]
    ++ concat [unsupported sub | (k, v) <- KM.toList o, sub <- children (k) v]
  where
    children "properties" (Object props) = KM.elems props
    children "items" v@(Object _) = [v]
    children _ _ = []
unsupported _ = []

-- | JSON Schema patterns are written for JavaScript regular expressions; the matcher here speaks POSIX. The two
-- agree on everything the schema uses except `\d`, which is translated. Anything else with a backslash, and
-- the "(?" group syntax, is refused by `unsupported` rather than risk a pattern that quietly matches wrongly.
posixPattern :: Text -> Text
posixPattern = T.replace "\\d" "[0-9]"

untranslatable :: Text -> Bool
untranslatable p = "\\" `T.isInfixOf` withoutDigits || "(?" `T.isInfixOf` p
  where
    withoutDigits = T.replace "\\d" "" p

-- | Every way the value breaks the schema, not just the first.
validate :: Object -> [Text] -> Value -> [Problem]
validate schema path value = concatMap keyword (KM.toList schema)
  where
    field = T.intercalate "." path
    named = "\"" <> field <> "\""

    keyword (key, rule) = case (key, rule) of
      ("type", String t)
        | not (hasType t) -> [named <> " must be " <> typeName t <> "."]
      ("required", Array names) ->
        [ "\"" <> n <> "\" is required."
        | String n <- toList names, Object o <- [value], not (KM.member (n) o) ]
      ("additionalProperties", Bool False) ->
        [ "\"" <> k <> "\" is not a known field. Check the spelling, or see schema/post.schema.json."
        | Object o <- [value], Just (Object props) <- [KM.lookup "properties" schema]
        , k <- KM.keys o, not (KM.member k props) ]
      ("properties", Object props) ->
        concat
          [ validate sub (path ++ [k]) child
          | Object o <- [value], (k, Object sub) <- KM.toList props, Just child <- [KM.lookup k o] ]
      ("minLength", Number n) ->
        [named <> " must have at least " <> count n <> " characters." | String s <- [value], fromIntegral (T.length s) < n]
      ("maxLength", Number n) ->
        [named <> " must have at most " <> count n <> " characters." | String s <- [value], fromIntegral (T.length s) > n]
      ("pattern", String p) ->
        [named <> " has the wrong format." <> hint | String s <- [value], not (matches p s)]
      ("minItems", Number n) ->
        [named <> " must have at least " <> count n <> " item(s)." | Array xs <- [value], fromIntegral (length xs) < n]
      ("maxItems", Number n) ->
        [named <> " must have at most " <> count n <> " item(s)." | Array xs <- [value], fromIntegral (length xs) > n]
      ("uniqueItems", Bool True) ->
        [named <> " lists the same tag more than once." | Array xs <- [value], length (nub (toList xs)) /= length xs]
      ("items", Object sub) ->
        concat [validate sub (path ++ [T.pack (show i)]) item | Array xs <- [value], (i, item) <- zip [0 :: Int ..] (toList xs)]
      _ -> []

    hasType t = case (t, value) of
      ("object", Object _) -> True
      ("array", Array _) -> True
      ("string", String _) -> True
      ("boolean", Bool _) -> True
      ("number", Number _) -> True
      ("null", Null) -> True
      _ -> False

    count n = T.pack (show (floor n :: Integer))

    matches p s = T.unpack s =~ T.unpack (posixPattern p)

    hint
      | field == "date" = " Use YYYY-MM-DD, for example 2026-12-01."
      | field == "time" = " Use HH:MM on a 24-hour clock in UTC, in quotes, for example \"14:30\"."
      | "tags" `T.isPrefixOf` field = " Tags are lowercase words joined by hyphens, like \"supply-chain\"."
      | otherwise = ""

    typeName t = case t of
      "string" -> "text"
      "array" -> "a list"
      "object" -> "a set of \"key: value\" lines"
      "boolean" -> "true or false"
      other -> other

-- ---------------------------------------------------------------------------------------------------------
-- Checking the content folder

-- | Checks every entry: one folder per post, each holding an index.md. Returns (file, problem) pairs.
checkContent :: Object -> [(Text, Entry)] -> [(Text, Problem)]
checkContent schema = concatMap one
  where
    one (name, Loose) =
      [(file name, "Posts live in their own folder: move this to content/<slug>/index.md.")]
    one (name, Folder Nothing) =
      [(file name <> "/", "This folder has no index.md.")]
    one (name, Folder (Just bytes)) =
      let target = file name <> "/index.md"
       in case TE.decodeUtf8' bytes of
            Left _ -> [(target, "The file is not valid UTF-8 text.")]
            Right markdown -> [(target, problem) | problem <- checkPost schema name markdown]
    file name = "content/" <> name

loadContent :: FilePath -> IO [(Text, Entry)]
loadContent dir = do
  names <- sort <$> listDirectory dir
  forM names $ \name -> do
    isFolder <- doesDirectoryExist (dir </> name)
    if not isFolder
      then pure (T.pack name, Loose)
      else do
        let index = dir </> name </> "index.md"
        hasIndex <- doesFileExist index
        contents <- if hasIndex then Just <$> BS.readFile index else pure Nothing
        pure (T.pack name, Folder contents)

loadSchema :: FilePath -> IO Object
loadSchema root = do
  let file = root </> "schema" </> "post.schema.json"
  result <- try (BS.readFile file) :: IO (Either IOException BS.ByteString)
  bytes <- either (const (bail ("Cannot read " ++ file ++ ". Run this from the repository root."))) pure result
  case parseYaml bytes of
    Left err -> bail (file ++ " is not valid JSON: " ++ T.unpack err)
    Right schema@(Object o) -> case unsupported schema of
      [] -> pure o
      keys -> bail (file ++ " uses JSON Schema this checker does not apply: " ++ T.unpack (T.intercalate ", " keys))
    Right _ -> bail (file ++ " must be a JSON object.")

-- | Stops with a message and exit code 2: the checker could not run, as opposed to a post failing (1).
bail :: String -> IO a
bail message = hPutStrLn stderr message >> exitWith (ExitFailure 2)

-- ---------------------------------------------------------------------------------------------------------
-- Running it

main :: IO ()
main = do
  hSetEncoding stdout utf8
  hSetEncoding stderr utf8
  args <- getArgs
  case args of
    ["--test"] -> loadSchema "." >>= runTests
    [] -> run "."
    [root] | not ("-" `isPrefixOf` root) -> run root
    _ -> bail "usage: cabal run scripts/check.hs [-- <repository root> | --test]"

run :: FilePath -> IO ()
run root = do
  schema <- loadSchema root
  let contentDir = root </> "content"
  found <- doesDirectoryExist contentDir
  unless found (bail "There is no content/ folder to check.")
  entries <- loadContent contentDir
  inActions <- (== Just "true") <$> lookupEnv "GITHUB_ACTIONS"
  let problems = checkContent schema entries
  mapM_ (TIO.hPutStrLn stderr . render inActions) problems
  if null problems
    then putStrLn (plural (length entries) "post" ++ " checked, no problems.")
    else do
      hPutStrLn stderr ("\n" ++ plural (length problems) "problem" ++ " found.")
      exitWith (ExitFailure 1)

-- | In GitHub Actions a problem becomes an annotation on the file; elsewhere it is two plain lines.
render :: Bool -> (Text, Problem) -> Text
render True (file, message) = "::error file=" <> escapeProperty file <> "::" <> escapeData message
render False (file, message) = file <> "\n  " <> message

-- | The escapes GitHub's workflow commands need, so a message can never end the command early.
escapeData, escapeProperty :: Text -> Text
escapeData = T.replace "\n" "%0A" . T.replace "\r" "%0D" . T.replace "%" "%25"
escapeProperty = T.replace "," "%2C" . T.replace ":" "%3A" . escapeData

plural :: Int -> String -> String
plural n word = show n ++ " " ++ word ++ (if n == 1 then "" else "s")

-- ---------------------------------------------------------------------------------------------------------
-- Tests: `cabal run scripts/check.hs -- --test`

type Test = (String, Maybe String)

runTests :: Object -> IO ()
runTests schema = do
  real <- checkContent schema <$> loadContent "content"
  let results = tests schema ++ [expectEqual "passes the posts in this repository" real []]
  mapM_ (\(name, failure) -> putStrLn (maybe "ok - " (const "not ok - ") failure ++ name) >> maybe (pure ()) (putStrLn . ("    " ++)) failure) results
  let failed = length [() | (_, Just _) <- results]
  putStrLn (show (length results) ++ " tests, " ++ show failed ++ " failed")
  unless (failed == 0) (exitWith (ExitFailure 1))

expectEqual :: (Eq a, Show a) => String -> a -> a -> Test
expectEqual name actual expected
  | actual == expected = (name, Nothing)
  | otherwise = (name, Just ("expected " ++ show expected ++ "\n    but got  " ++ show actual))

-- | Passes when every fragment appears somewhere in the problems.
expectMentions :: String -> [Problem] -> [Text] -> Test
expectMentions name problems fragments
  | null missing = (name, Nothing)
  | otherwise = (name, Just ("expected the problems to mention " ++ show missing ++ " but got " ++ show problems))
  where
    missing = [f | f <- fragments, not (any (f `T.isInfixOf`) problems)]

-- | A post with sensible defaults. A field mapped to Nothing is left out, Just replaces or adds it.
post :: [(Text, Maybe Text)] -> Text
post overrides =
  T.unlines (["---"] ++ [k <> ": " <> v | k <- order, Just v <- [field k]] ++ ["---", "", "Body text."])
  where
    order = ["title", "date", "time", "summary", "tags", "draft", "tag"]
    defaults =
      [ ("title", "\"A fine headline\"")
      , ("date", "2026-12-01")
      , ("summary", "A summary that is comfortably longer than twenty characters.")
      , ("tags", "[ransomware, supply-chain]")
      ]
    field k = case lookup k overrides of
      Just override -> override
      Nothing -> lookup k defaults

tests :: Object -> [Test]
tests schema =
  [ expectEqual "accepts a complete post" (check (post [])) []
  , expectEqual "accepts the optional draft flag" (check (post [("draft", Just "true")])) []
  , expectEqual "accepts Windows line endings" (check (T.replace "\n" "\r\n" (post []))) []
  , expectEqual "accepts a byte order mark" (check ("\xFEFF" <> post [])) []
  , expectEqual "accepts trailing spaces after the --- lines" (check (T.replace "---\n" "---  \n" (post []))) []
  , expectEqual "names a missing required field" (check (post [("summary", Nothing)])) ["\"summary\" is required."]
  , expectMentions "rejects a misspelt field instead of ignoring it" (check (post [("tag", Just "[oops]")])) ["\"tag\" is not a known field"]
  , expectMentions "rejects a date in the wrong shape" (check (post [("date", Just "1/12/2026")])) ["\"date\" has the wrong format.", "YYYY-MM-DD"]
  , expectEqual "accepts a time of day" (check (post [("time", Just "\"14:30\"")])) []
  , expectEqual "accepts the first and last minutes of the day" (check (post [("time", Just "\"00:00\"")]) ++ check (post [("time", Just "\"23:59\"")])) []
  , expectMentions "rejects a time that is not a time of day" (check (post [("time", Just "\"24:00\"")])) ["\"time\" has the wrong format.", "HH:MM"]
  , expectMentions "rejects a time without its minutes" (check (post [("time", Just "\"14\"")])) ["\"time\" has the wrong format."]
  , expectMentions "rejects a date that does not exist" (check (post [("date", Just "2026-02-30")])) ["not a real calendar date"]
  , expectMentions "rejects a tag with capitals" (check (post [("tags", Just "[Ransomware]")])) ["\"tags.0\" has the wrong format."]
  , expectMentions "rejects a tag with a space" (check (post [("tags", Just "[supply chain]")])) ["\"tags.0\" has the wrong format."]
  , expectMentions "rejects repeated tags" (check (post [("tags", Just "[a, a]")])) ["same tag more than once"]
  , expectMentions "rejects an empty tag list" (check (post [("tags", Just "[]")])) ["\"tags\" must have at least 1 item(s)."]
  , expectMentions "rejects a summary that is too short" (check (post [("summary", Just "Too short")])) ["\"summary\" must have at least 20 characters."]
  , expectMentions "rejects a draft flag that is not true or false" (check (post [("draft", Just "maybe")])) ["\"draft\" must be true or false."]
  , expectEqual "reports every problem at once" (length (check (post [("title", Nothing), ("date", Just "soon"), ("tags", Nothing)]))) 3
  , expectMentions "rejects a field written twice" (check (T.replace "date: 2026-12-01\n" "date: 2026-12-01\ndate: 2026-12-02\n" (post []))) ["not valid YAML"]
  , expectMentions "asks for frontmatter when there is none" (check "Just some text.\n") ["must start with a frontmatter block"]
  , expectMentions "explains broken YAML" (check "---\ntitle: \"unterminated\n---\n\nBody\n") ["not valid YAML"]
  , expectMentions "insists on a key: value block" (check "---\n- one\n- two\n---\n\nBody\n") ["\"key: value\" lines"]
  , expectMentions "rejects a post with no body" (check (T.replace "Body text.\n" "" (post []))) ["no text after the frontmatter"]
  , expectMentions "rejects a folder name that is not a clean slug" (checkPost schema "Patch_Tuesday" (post [])) ["lowercase words joined by hyphens"]
  , expectEqual "slugs: accepts words and digits" (map isSlug ["a", "patch-tuesday-2026", "cve-2026-1234"]) [True, True, True]
  , expectEqual "slugs: rejects the rest" (map isSlug ["", "-a", "a-", "a--b", "A", "a_b", "a b", "ä"]) (replicate 8 False)
  , expectEqual "passes a folder of valid posts" (checkContent schema [("first-post", folder (post [])), ("second-post", folder (post []))]) []
  , expectEqual
      "points at the file that has the problem"
      (map fst (checkContent schema [("broken-post", folder (post [("date", Just "soon")]))]))
      ["content/broken-post/index.md"]
  , expectEqual
      "flags a folder with no index.md and a loose file"
      (map fst (checkContent schema [("empty-folder", Folder Nothing), ("loose-post.md", Loose)]))
      ["content/empty-folder/", "content/loose-post.md"]
  , expectMentions "flags a file that is not UTF-8" (map snd (checkContent schema [("bad-bytes", Folder (Just (BS.pack [0xff, 0xfe, 0x00])))])) ["not valid UTF-8"]
  , expectEqual "refuses a schema keyword it would skip" (unsupported (Object (KM.fromList [("format", String "date")]))) ["format"]
  , expectEqual "accepts the pattern escapes it can translate" (unsupported (patternSchema "^\\d{4}-[a-z]+(-x)*$")) []
  , expectEqual "refuses a pattern escape it cannot translate" (unsupported (patternSchema "^\\w+$")) ["pattern ^\\w+$"]
  , expectEqual "escapes annotations so a message cannot end the command" (escapeData "100%\nnext") "100%25%0Anext"
  , expectEqual "escapes annotation file names" (escapeProperty "a,b:c") "a%2Cb%3Ac"
  ]
  where
    check = checkPost schema "a-fine-post"
    folder = Folder . Just . TE.encodeUtf8
    patternSchema p = Object (KM.fromList [("pattern", String p)])
