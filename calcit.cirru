
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |command
  :entries $ {} $ :default
    {} (:description |) (:init-fn 'command.test/main!) (:mode :native) (:reload-fn 'command.test/reload!) (:target :native)
      :feature-policy $ {}
      :modules $ []
      :type-slots $ {}
  :files $ {}
    'command.args $ %{} 'FileEntry
      :defs $ {}
        'CliParseError $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum CliParseError (:unknown-flag String) (:missing-value String) (:unexpected-value String) (:unknown-subcommand String)
          :examples $ []
          :schema $ quote EnumDef
        'CliSpec $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct CliSpec (:name String) (:description String)
            :flags $ List FlagSpec
            :subcommands $ List SubcommandSpec
          :examples $ []
          :schema $ quote StructDef
        'FlagKind $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum FlagKind (:bool) (:value)
          :examples $ []
          :schema $ quote EnumDef
        'FlagSpec $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct FlagSpec (:name String)
            :short $ Option String
            :kind FlagKind
            :description String
          :examples $ []
          :schema $ quote StructDef
        'ParsedCommand $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct ParsedCommand
            :subcommand $ Option String
            :flags $ Map String Bool
            :options $ Map String String
            :positionals $ List String
            :help-requested Bool
          :examples $ []
          :schema $ quote StructDef
        'ShortStep $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct ShortStep
            :flags $ Map String Bool
            :options $ Map String String
            :help-requested Bool
            :next-idx Number
          :examples $ []
          :schema $ quote StructDef
        'SubcommandSpec $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct SubcommandSpec (:name String) (:description String)
            :flags $ List FlagSpec
          :examples $ []
          :schema $ quote StructDef
        'bool-flag $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn bool-flag (name short description)
            fn-type $ Fn String (Option String) String $ -> FlagSpec
            FlagSpec :name name :short short :kind (FlagKind :bool) :description description
          :examples $ []
        'find-long-flag $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn find-long-flag (flags name)
            fn-type $ Fn (List FlagSpec) String $ -> (Option FlagSpec)
            let
                total $ &list:count flags
              loop
                  idx 0
                if (>= idx total) None $ let
                    flag $ &list:nth flags idx
                  if
                    = (:name flag) name
                    Some flag
                    recur $ &+ idx 1
          :examples $ []
        'find-short-flag $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn find-short-flag (flags short-name)
            fn-type $ Fn (List FlagSpec) String $ -> (Option FlagSpec)
            let
                total $ &list:count flags
              loop
                  idx 0
                if (>= idx total) None $ let
                    flag $ &list:nth flags idx
                  match (:short flag)
                    (:some s)
                      if (= s short-name) (Some flag)
                        recur $ &+ idx 1
                    (:none)
                      recur $ &+ idx 1
          :examples $ []
        'find-subcommand $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn find-subcommand (subcommands name)
            fn-type $ Fn (List SubcommandSpec) String $ -> (Option SubcommandSpec)
            let
                total $ &list:count subcommands
              loop
                  idx 0
                if (>= idx total) None $ let
                    sub $ &list:nth subcommands idx
                  if
                    = (:name sub) name
                    Some sub
                    recur $ &+ idx 1
          :examples $ []
        'format-error $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn format-error (err)
            fn-type $ Fn CliParseError $ -> String
            match err
              (:unknown-flag flag) (&str:concat "|Unknown flag: " flag)
              (:missing-value flag) (&str:concat "|Missing value for flag: " flag)
              (:unexpected-value flag) (&str:concat "|Flag does not accept a value: --" flag)
              (:unknown-subcommand name) (&str:concat "|Unknown subcommand: " name)
          :examples $ []
          :tests $ [] $ %{} 'TestEntry (:name |formats-all-variants)
            :code $ quote $ do
              assert=
                format-error $ CliParseError :unknown-flag |--foo
                , "|Unknown flag: --foo"
              assert=
                format-error $ CliParseError :missing-value |--out
                , "|Missing value for flag: --out"
              assert=
                format-error $ CliParseError :unexpected-value |verbose
                , "|Flag does not accept a value: --verbose"
              assert=
                format-error $ CliParseError :unknown-subcommand |bad
                , "|Unknown subcommand: bad"
        'format-flag-line $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn format-flag-line (flag)
            fn-type $ Fn FlagSpec $ -> String
            let
                short-prefix $ match (:short flag)
                  (:some s)
                    &str:concat (&str:concat "|  -" s) "|, --"
                  (:none) "|      --"
                value-suffix $ match (:kind flag)
                  (:bool) |
                  (:value) "| <value>"
                left $ &str:concat
                  &str:concat short-prefix $ :name flag
                  , value-suffix
              if
                &str:empty? $ :description flag
                , left $ &str:concat (&str:concat left "|  ") (:description flag)
          :examples $ []
        'format-usage $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn format-usage (spec)
            fn-type $ Fn CliSpec $ -> String
            let
                has-subs $ >
                  &list:count $ :subcommands spec
                  , 0
                usage-line $ if has-subs
                  &str:concat
                    &str:concat "|Usage: " $ :name spec
                    , "| <command> [options]"
                  &str:concat
                    &str:concat "|Usage: " $ :name spec
                    , "| [options]"
                lines0 $ [] usage-line
                lines1 $ if
                  &str:empty? $ :description spec
                  , lines0 $ append (append lines0 |) (:description spec)
                lines2 $ if has-subs
                  let
                      with-header $ append (append lines1 |) |Commands:
                    foldl (:subcommands spec) with-header $ fn (acc sub)
                      let
                          base $ &str:concat "|  " $ :name sub
                          line $ if
                            &str:empty? $ :description sub
                            , base $ &str:concat (&str:concat base "|  ") (:description sub)
                        append acc line
                  , lines1
                lines3 $ append (append lines2 |) |Options:
                lines4 $ foldl (:flags spec) lines3 $ fn (acc flag)
                  append acc $ format-flag-line flag
                lines5 $ append lines4 "|  -h, --help  Show help information"
              join-string lines5 $ char-from-code 10
          :examples $ []
          :tests $ [] $ %{} 'TestEntry (:name |generates-help-text)
            :code $ quote $ let
                empty-flags $ assert-type ([]) (List FlagSpec)
                spec-flags $ []
                  bool-flag |verbose (Some |v) "|Verbose logs"
                  value-flag |config None "|Config file"
                spec-subs $ [] $ SubcommandSpec :name |run :description "|Execute task" :flags empty-flags
                spec $ CliSpec :name |mycli :description "|Portable CLI" :flags spec-flags :subcommands spec-subs
                text $ format-usage spec
              assert= (starts-with? text "|Usage: mycli <command> [options]") true
              assert= (&str:includes? text "|Portable CLI") true
              assert= (&str:includes? text "|  run  Execute task") true
              assert= (&str:includes? text "|  -v, --verbose  Verbose logs") true
              assert= (&str:includes? text "|      --config <value>  Config file") true
              assert= (&str:includes? text "|  -h, --help  Show help information") true
        'merge-flags $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn merge-flags (base extra)
            fn-type $ Fn (List FlagSpec) (List FlagSpec)
              -> $ List FlagSpec
            foldl extra base $ fn (acc item) (append acc item)
          :examples $ []
        'parse-args $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-args (spec args)
            fn-type $ Fn CliSpec (List String)
              -> $ Result ParsedCommand CliParseError
            let
                total $ &list:count args
                has-subcommands $ >
                  &list:count $ :subcommands spec
                  , 0
                init-sub $ assert-type None $ Option String
                init-flags $ assert-type ({}) (Map String Bool)
                init-opts $ assert-type ({}) (Map String String)
                init-pos $ assert-type ([]) (List String)
              loop
                  idx 0
                  subcommand init-sub
                  active-flags $ :flags spec
                  flags init-flags
                  options init-opts
                  positionals init-pos
                  help-requested false
                  after-double-dash false
                if (>= idx total)
                  Result :ok $ ParsedCommand :subcommand subcommand :flags flags :options options :positionals positionals :help-requested help-requested
                  let
                      token $ &list:nth args idx
                    cond
                      after-double-dash $ recur (&+ idx 1) subcommand active-flags flags options (append positionals token) help-requested true
                      (= token |--)
                        recur (&+ idx 1) subcommand active-flags flags options positionals help-requested true
                      (= token |--help)
                        recur (&+ idx 1) subcommand active-flags flags options positionals true false
                      (starts-with? token |--)
                        let
                            raw $ &str:slice token 2 $ &str:count token
                          match (split-once raw |=)
                            (:some pair)
                              let
                                  key $ &list:nth pair 0
                                  val $ &list:nth pair 1
                                match (find-long-flag active-flags key)
                                  (:some flag-spec)
                                    match (:kind flag-spec)
                                      (:value)
                                        recur (&+ idx 1) subcommand active-flags flags
                                          assoc options (:name flag-spec) val
                                          , positionals help-requested false
                                      (:bool)
                                        Result :err $ CliParseError :unexpected-value $ :name flag-spec
                                  (:none)
                                    Result :err $ CliParseError :unknown-flag $ &str:concat |-- key
                            (:none)
                              match (find-long-flag active-flags raw)
                                (:some flag-spec)
                                  match (:kind flag-spec)
                                    (:bool)
                                      recur (&+ idx 1) subcommand active-flags
                                        assoc flags (:name flag-spec) true
                                        , options positionals help-requested false
                                    (:value)
                                      if
                                        < (&+ idx 1) total
                                        let
                                            next-val $ &list:nth args $ &+ idx 1
                                          recur (&+ idx 2) subcommand active-flags flags
                                            assoc options (:name flag-spec) next-val
                                            , positionals help-requested false
                                        Result :err $ CliParseError :missing-value token
                                (:none)
                                  Result :err $ CliParseError :unknown-flag token
                      (and (starts-with? token |-) (> (&str:count token) 1))
                        match (parse-short-token active-flags args idx token flags options help-requested)
                          (:ok step)
                            recur (:next-idx step) subcommand active-flags (:flags step) (:options step) positionals (:help-requested step) false
                          (:err e) (Result :err e)
                      (and has-subcommands (= subcommand None) (= (&list:count positionals) 0))
                        match
                          find-subcommand (:subcommands spec) token
                          (:some sub)
                            recur (&+ idx 1)
                              Some $ :name sub
                              merge-flags active-flags $ :flags sub
                              , flags options positionals help-requested false
                          (:none)
                            Result :err $ CliParseError :unknown-subcommand token
                      true $ recur (&+ idx 1) subcommand active-flags flags options (append positionals token) help-requested false
          :examples $ []
          :tests $ []
            %{} 'TestEntry (:name |basic-flags-and-options)
              :code $ quote $ let
                  spec-flags $ []
                    bool-flag |verbose (Some |v) "|Verbose output"
                    value-flag |output (Some |o) "|Output file"
                    value-flag |format None "|Output format"
                  spec-subs $ assert-type ([]) (List SubcommandSpec)
                  spec $ CliSpec :name |demo :description "|Demo tool" :flags spec-flags :subcommands spec-subs
                  res $ parse-args spec $ [] |--verbose |--output=out.txt |--format |json |input.cirru
                match res
                  (:ok parsed)
                    do
                      assert= (:subcommand parsed) None
                      assert= (:flags parsed)
                        {} $ |verbose true
                      assert= (:options parsed)
                        {} (|output |out.txt) (|format |json)
                      assert= (:positionals parsed) ([] |input.cirru)
                      assert= (:help-requested parsed) false
                  (:err e)
                    raise $ format-error e
            %{} 'TestEntry (:name |short-flags-and-terminator)
              :code $ quote $ let
                  spec-flags $ []
                    bool-flag |verbose (Some |v) |Verbose
                    bool-flag |force (Some |f) |Force
                    value-flag |output (Some |o) |Output
                  spec-subs $ assert-type ([]) (List SubcommandSpec)
                  spec $ CliSpec :name |demo :description | :flags spec-flags :subcommands spec-subs
                  res $ parse-args spec $ [] |-vf |-o |dist/app.wasm |-- |--not-a-flag |-x
                match res
                  (:ok parsed)
                    do
                      assert= (:flags parsed)
                        {} (|verbose true) (|force true)
                      assert= (:options parsed)
                        {} $ |output |dist/app.wasm
                      assert= (:positionals parsed) ([] |--not-a-flag |-x)
                      assert= (:help-requested parsed) false
                  (:err e)
                    raise $ format-error e
            %{} 'TestEntry (:name |subcommands-and-help)
              :code $ quote $ let
                  build-flags $ [] $ value-flag |target (Some |t) "|Target triple"
                  empty-flags $ assert-type ([]) (List FlagSpec)
                  spec-flags $ [] $ bool-flag |quiet (Some |q) "|Quiet mode"
                  spec-subs $ [] (SubcommandSpec :name |build :description "|Build project" :flags build-flags) (SubcommandSpec :name |test :description "|Run tests" :flags empty-flags)
                  spec $ CliSpec :name |tool :description "|Multi-command CLI" :flags spec-flags :subcommands spec-subs
                  res $ parse-args spec $ [] |-q |build |--target=wasm32-wasip2 |src/main.cirru
                  help-res $ parse-args spec $ [] |--help
                match res
                  (:ok parsed)
                    do
                      assert= (:subcommand parsed) (Some |build)
                      assert= (:flags parsed)
                        {} $ |quiet true
                      assert= (:options parsed)
                        {} $ |target |wasm32-wasip2
                      assert= (:positionals parsed) ([] |src/main.cirru)
                      assert= (:help-requested parsed) false
                  (:err e)
                    raise $ format-error e
                match help-res
                  (:ok parsed)
                    assert= (:help-requested parsed) true
                  (:err e)
                    raise $ format-error e
            %{} 'TestEntry (:name |error-cases)
              :code $ quote $ let
                  empty-flags $ assert-type ([]) (List FlagSpec)
                  spec-flags $ []
                    bool-flag |verbose (Some |v) |Verbose
                    value-flag |output (Some |o) |Output
                  spec-subs $ [] $ SubcommandSpec :name |run :description |Run :flags empty-flags
                  spec $ CliSpec :name |tool :description | :flags spec-flags :subcommands spec-subs
                assert=
                  parse-args spec $ [] |--unknown
                  Result :err $ CliParseError :unknown-flag |--unknown
                assert=
                  parse-args spec $ [] |--output
                  Result :err $ CliParseError :missing-value |--output
                assert=
                  parse-args spec $ [] |--verbose=1
                  Result :err $ CliParseError :unexpected-value |verbose
                assert=
                  parse-args spec $ [] |deploy
                  Result :err $ CliParseError :unknown-subcommand |deploy
        'parse-short-token $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-short-token (active-flags args idx token flags options help-requested)
            fn-type $ Fn (List FlagSpec) (List String) Number String (Map String Bool) (Map String String) Bool $ -> (Result ShortStep CliParseError)
            let
                total $ &list:count args
                body $ &str:slice token 1 $ &str:count token
                body-len $ &str:count body
              match (split-once body |=)
                (:some pair)
                  let
                      short-key $ &list:nth pair 0
                      val $ &list:nth pair 1
                    match (find-short-flag active-flags short-key)
                      (:some flag-spec)
                        match (:kind flag-spec)
                          (:value)
                            Result :ok $ ShortStep :flags flags :options
                              assoc options (:name flag-spec) val
                              , :help-requested help-requested :next-idx $ &+ idx 1
                          (:bool)
                            Result :err $ CliParseError :unexpected-value $ :name flag-spec
                      (:none)
                        Result :err $ CliParseError :unknown-flag token
                (:none)
                  loop
                      pos 0
                      cur-flags flags
                      cur-opts options
                      cur-help help-requested
                    if (>= pos body-len)
                      Result :ok $ ShortStep :flags cur-flags :options cur-opts :help-requested cur-help :next-idx $ &+ idx 1
                      let
                          ch $ &str:slice body pos $ &+ pos 1
                        if (= ch |h)
                          recur (&+ pos 1) cur-flags cur-opts true
                          match (find-short-flag active-flags ch)
                            (:some flag-spec)
                              match (:kind flag-spec)
                                (:bool)
                                  recur (&+ pos 1)
                                    assoc cur-flags (:name flag-spec) true
                                    , cur-opts cur-help
                                (:value)
                                  if
                                    < (&+ pos 1) body-len
                                    let
                                        attached $ &str:slice body (&+ pos 1) body-len
                                      Result :ok $ ShortStep :flags cur-flags :options
                                        assoc cur-opts (:name flag-spec) attached
                                        , :help-requested cur-help :next-idx $ &+ idx 1
                                    if
                                      < (&+ idx 1) total
                                      let
                                          next-val $ &list:nth args $ &+ idx 1
                                        Result :ok $ ShortStep :flags cur-flags :options
                                          assoc cur-opts (:name flag-spec) next-val
                                          , :help-requested cur-help :next-idx $ &+ idx 2
                                      Result :err $ CliParseError :missing-value $ &str:concat |- ch
                            (:none)
                              Result :err $ CliParseError :unknown-flag $ &str:concat |- ch
          :examples $ []
        'value-flag $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn value-flag (name short description)
            fn-type $ Fn String (Option String) String $ -> FlagSpec
            FlagSpec :name name :short short :kind (FlagKind :value) :description description
          :examples $ []
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns command.args
    'command.cli $ %{} 'FileEntry
      :defs $ {} $ 'parse-current-args
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-current-args (spec)
            fn-type $ Fn CliSpec $ -> (Result ParsedCommand CliParseError)
            parse-args spec $ rest $ get-args
          :examples $ []
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns command.cli
          :require $ command.args :refer $ CliSpec ParsedCommand CliParseError parse-args
    'command.core $ %{} 'FileEntry
      :defs $ {} $ 'run-command
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defn run-command (name args)
            let
                argv $ match args
                  (:none) ([] name)
                  (:some xs) (prepend xs name)
              decode-map-as
                &call-dylib-edn (get-dylib-path |/dylibs/libcalcit_command) |run_command & argv
                , 'String
          :examples $ []
          :schema $ quote $ Fn String
            Option $ List String
            -> String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns command.core
          :require $ command.util :refer $ get-dylib-path
    'command.test $ %{} 'FileEntry
      :defs $ {}
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! () (run-tests)
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io)
        'reload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reload! () &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit)
        'run-tests $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn run-tests () (println "|%%%% test for lib") (println calcit-filename calcit-dirname)
            println $ run-command |ls
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns command.test
          :require
            command.core :refer $ run-command
            command.$meta :refer $ calcit-dirname calcit-filename
    'command.util $ %{} 'FileEntry
      :defs $ {}
        'get-dylib-ext $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defmacro get-dylib-ext ()
            match (&get-os) (:macos |.dylib) (:windows |.dll) (_ |.so)
          :examples $ []
          :schema $ quote $ Macro
            -> $ Expr String
            :capabilities :platform-read
        'get-dylib-path $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn get-dylib-path (p)
            str (or-current-path calcit-dirname) p $ get-dylib-ext
          :examples $ []
          :schema $ quote $ Fn String (-> String)
        'or-current-path $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn or-current-path (p)
            if (blank? p) |. p
          :examples $ []
          :schema $ quote $ Fn String (-> String)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns command.util
          :require $ command.$meta :refer $ calcit-dirname
