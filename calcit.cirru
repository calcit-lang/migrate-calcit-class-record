
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |app
  :entries $ {} $ :default
    {} (:description |) (:init-fn 'app.main/main!) (:mode :js) (:reload-fn 'app.main/reload!) (:target :browser)
      :feature-policy $ {}
      :modules $ [] |respo.calcit/ |respo-ui.calcit/ |reel.calcit/
      :type-slots $ {} $ :dispatch-op 'app.types/Op
  :files $ {}
    'app.comp.container $ %{} 'FileEntry
      :defs $ {}
        'as-map $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn as-map (data)
            match data
              (:map entries) entries
              (:record _ entries) entries
              _ $ raise |Expected_map
          :examples $ []
          :schema $ quote $ Fn types/RawEdn
            -> $ List types/EdnEntry
          :tests $ []
            %{} 'TestEntry (:name |legacy-map-boundary)
              :code $ quote $ let
                  entries $ []
                    types/EdnEntry :key (types/RawEdn :str |x) :val $ types/RawEdn :num 1
                    types/EdnEntry :key (types/RawEdn :num 42) :val $ types/RawEdn :bool false
                assert= entries $ as-map $ types/RawEdn :map entries
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap |Expected_map) (:name |rejects-non-map)
              :code $ quote $ as-map (types/RawEdn :bool false)
              :tags $ #{} :unit
        'comp-container $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-container (reel on-control)
            let
                store $ :store reel
                states $ :states store
                cursor $ extract-cursor states
                state $ match (get states :data)
                  (:some value)
                    match (types/state-from-value value)
                      (:some checked) checked
                      (:none) (raise "|Expected a State value")
                  (:none) (types/State :content | :next-data None)
                display-text $ .unwrap-or (:next-data state) |
              div
                {} $ :class-name $ str-spaced css/fullscreen css/global css/row
                textarea $ {}
                  :value $ :content state
                  :placeholder |Content
                  :class-name $ str-spaced css/expand css/textarea css/font-code!
                  :style $ {} (:white-space :pre) (:font-size 12)
                  :on-input $ fn (e d!)
                    fn-type $ Fn respo.schema/RespoEvent
                      Fn types/Op (-> Unit) (:features :io :state)
                      -> Unit
                      :features :io :state
                    d! $ app.types/Op :states cursor $ assoc state :content (event-value e)
                  :on $ {} $ :paste
                    fn (e d!)
                      fn-type $ Fn respo.schema/RespoEvent
                        Fn types/Op (-> Unit) (:features :io :state)
                        -> Unit
                        :features :io :state
                      d! $ app.types/Op :states cursor $ assoc state :next-data None
                      d! $ app.types/Op :interact
                space-x 2
                div
                  {} $ :class-name $ str-spaced css/column css/expand
                  div ({})
                    button $ {} (:class-name css/button) (:inner-text |Convert_Calcit)
                      :on-click $ fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn types/Op (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :state
                        d! $ app.types/Op :states cursor $ assoc state :next-data
                          Some $ parse-and-transform (:content state) transform-snapshot
                        d! $ app.types/Op :interact
                    space-x 8
                    button $ {} (:class-name css/button) (:inner-text |Convert_Compact)
                      :on-click $ fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn types/Op (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :state
                        d! $ app.types/Op :states cursor $ assoc state :next-data
                          Some $ parse-and-transform (:content state) transform-compact
                        d! $ app.types/Op :interact
                    space-x 8
                    button $ {} (:class-name css/button) (:inner-text |FileEntry)
                      :on-click $ fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn types/Op (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :state
                        d! $ app.types/Op :states cursor $ assoc state :next-data
                          Some $ parse-and-transform (:content state) transform-file-entry
                        d! $ app.types/Op :interact
                  textarea $ {} (:value display-text)
                    :class-name $ str-spaced css/expand css/textarea css/font-code!
                    :placeholder |data
                    :style $ {} (:white-space :pre) (:font-size 12)
                    :disabled true
                  comp-copy $ if
                    and (:interacted? store)
                      .some? $ :next-data state
                    Some display-text
                    , None
                if dev?
                  Some $ comp-typed-reel (>> states :reel) reel ({}) on-control
                  , None
          :examples $ []
          :schema $ quote $ Fn (reel.typed/State types/Op types/Store)
            Fn reel.typed/Control (-> Unit) (:features :io :state)
            -> respo.schema/Component
            :features :io :state
        'comp-copy $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-copy (text)
            [] (effect-copy text)
              span $ {}
          :examples $ []
          :schema $ quote $ Fn (Option String) (-> respo.schema/Component) (:features :io)
        'effect-copy $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defeffect effect-copy (raw-content) (action el at?)
            let
                content $ decode-map-as raw-content $ Option String
                copy-fn! $ js-cast copy! $ Fn String (-> Unit) (:features :io :js-ffi)
              println "|Copy Effect:" action $ .some? content
              when (= action :update)
                match content
                  (:some text)
                    do (copy-fn! text)
                      println |Copied! $ .len text
                  (:none) &unit
              , &unit
          :examples $ []
          :schema $ quote $ Fn (Option String) (-> respo.schema/Effect) (:features :io :js-ffi)
        'extract-cursor $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn extract-cursor (states)
            match (get states :cursor)
              (:some value)
                match value
                  (List items)
                    let
                        init $ assert-type ([]) (List respo.schema/CoordKey)
                      foldl items init $ fn (acc item)
                        match item
                          (Tag t) (.append acc t)
                          (String s) (.append acc s)
                          (Number n) (.append acc n)
                          _ acc
                  _ $ []
              (:none) ([])
          :examples $ []
          :schema $ quote $ Fn respo.schema/States
            -> $ List respo.schema/CoordKey
        'map-field $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn map-field (entries key)
            match (types/entries-get entries key)
              (:some value) (as-map value)
              (:none) (raise |Expected_map)
          :examples $ []
          :schema $ quote $ Fn (List types/EdnEntry) types/RawEdn
            -> $ List types/EdnEntry
        'parse-and-transform $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-and-transform (text transform)
            match (types/parse-raw-edn text)
              (:ok parsed)
                types/format-raw-edn $ transform parsed
              (:err msg) (raise msg)
          :examples $ []
          :schema $ quote $ Fn String
            Fn types/RawEdn $ -> types/RawEdn
            -> String
        'transform-code $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn transform-code (expr)
            let
                source $ as-map expr
                by-val $ .unwrap-or
                  types/entries-get source $ types/RawEdn :tag |by
                  types/RawEdn :nil
                at-val $ .unwrap-or
                  types/entries-get source $ types/RawEdn :tag |at
                  types/RawEdn :nil
                text-val $ .unwrap-or
                  types/entries-get source $ types/RawEdn :tag |text
                  types/RawEdn :nil
                expr? $ match
                  types/entries-get source $ types/RawEdn :tag |type
                  (:some kind)
                    = kind $ types/RawEdn :tag |expr
                  (:none) false
              if expr?
                let
                    data-entries $ map
                      map-field source $ types/RawEdn :tag |data
                      fn (entry)
                        types/EdnEntry :key (:key entry) :val $ transform-code $ :val entry
                  types/RawEdn :record |Expr $ []
                    types/EdnEntry :key (types/RawEdn :tag |by) :val by-val
                    types/EdnEntry :key (types/RawEdn :tag |at) :val at-val
                    types/EdnEntry :key (types/RawEdn :tag |data) :val $ types/RawEdn :map data-entries
                types/RawEdn :record |Leaf $ []
                  types/EdnEntry :key (types/RawEdn :tag |by) :val by-val
                  types/EdnEntry :key (types/RawEdn :tag |at) :val at-val
                  types/EdnEntry :key (types/RawEdn :tag |text) :val text-val
          :examples $ []
          :schema $ quote $ Fn types/RawEdn (-> types/RawEdn)
        'transform-compact $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn transform-compact (data)
            let
                root $ as-map data
                files $ map-field root $ types/RawEdn :tag |files
                next-files $ map files $ fn (file-entry)
                  let
                      file-map $ as-map $ :val file-entry
                      ns-val $ .unwrap-or
                        types/entries-get file-map $ types/RawEdn :tag |ns
                        types/RawEdn :nil
                      defs $ map-field file-map $ types/RawEdn :tag |defs
                      next-defs $ map defs $ fn (def-entry)
                        types/EdnEntry :key (:key def-entry) :val $ types/RawEdn :record |CodeEntry $ []
                          types/EdnEntry :key (types/RawEdn :tag |doc) :val $ types/RawEdn :str |
                          types/EdnEntry :key (types/RawEdn :tag |code) :val $ :val def-entry
                      next-ns $ types/RawEdn :record |CodeEntry $ []
                        types/EdnEntry :key (types/RawEdn :tag |doc) :val $ types/RawEdn :str |
                        types/EdnEntry :key (types/RawEdn :tag |code) :val ns-val
                      with-ns $ types/entries-assoc file-map (types/RawEdn :tag |ns) next-ns
                      with-defs $ types/entries-assoc with-ns (types/RawEdn :tag |defs) (types/RawEdn :map next-defs)
                    types/EdnEntry :key (:key file-entry) :val $ types/RawEdn :map with-defs
              types/RawEdn :map $ types/entries-assoc root (types/RawEdn :tag |files) (types/RawEdn :map next-files)
          :examples $ []
          :schema $ quote $ Fn types/RawEdn (-> types/RawEdn)
        'transform-file-entry $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn transform-file-entry (snapshot)
            let
                root $ as-map snapshot
                files $ map-field root $ types/RawEdn :tag |files
                next-files $ map files $ fn (file-entry)
                  let
                      file-map $ as-map $ :val file-entry
                      ns-val $ .unwrap-or
                        types/entries-get file-map $ types/RawEdn :tag |ns
                        types/RawEdn :nil
                      defs-val $ .unwrap-or
                        types/entries-get file-map $ types/RawEdn :tag |defs
                        types/RawEdn :nil
                    types/EdnEntry :key (:key file-entry) :val $ types/RawEdn :record |FileEntry $ []
                      types/EdnEntry :key (types/RawEdn :tag |ns) :val ns-val
                      types/EdnEntry :key (types/RawEdn :tag |defs) :val defs-val
              types/RawEdn :map $ types/entries-assoc root (types/RawEdn :tag |files) (types/RawEdn :map next-files)
          :examples $ []
          :schema $ quote $ Fn types/RawEdn (-> types/RawEdn)
        'transform-snapshot $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn transform-snapshot (snapshot)
            let
                root $ as-map snapshot
                ir $ map-field root $ types/RawEdn :tag |ir
                pkg-val $ .unwrap-or
                  types/entries-get ir $ types/RawEdn :tag |package
                  types/RawEdn :nil
                files $ map-field ir $ types/RawEdn :tag |files
                next-files $ map files $ fn (file-entry)
                  let
                      file-map $ as-map $ :val file-entry
                      ns-val $ .unwrap-or
                        types/entries-get file-map $ types/RawEdn :tag |ns
                        types/RawEdn :nil
                      defs $ map-field file-map $ types/RawEdn :tag |defs
                      next-defs $ map defs $ fn (def-entry)
                        types/EdnEntry :key (:key def-entry) :val $ types/RawEdn :record |CodeEntry $ []
                          types/EdnEntry :key (types/RawEdn :tag |doc) :val $ types/RawEdn :str |
                          types/EdnEntry :key (types/RawEdn :tag |code) :val $ transform-code $ :val def-entry
                      next-ns $ types/RawEdn :record |CodeEntry $ []
                        types/EdnEntry :key (types/RawEdn :tag |doc) :val $ types/RawEdn :str |
                        types/EdnEntry :key (types/RawEdn :tag |code) :val $ transform-code ns-val
                    types/EdnEntry :key (:key file-entry) :val $ types/RawEdn :record |FileEntry $ []
                      types/EdnEntry :key (types/RawEdn :tag |ns) :val next-ns
                      types/EdnEntry :key (types/RawEdn :tag |defs) :val $ types/RawEdn :map next-defs
                without-ir $ types/entries-dissoc root $ types/RawEdn :tag |ir
                with-pkg $ types/entries-assoc without-ir (types/RawEdn :tag |package) pkg-val
                with-files $ types/entries-assoc with-pkg (types/RawEdn :tag |files) (types/RawEdn :map next-files)
              types/RawEdn :map with-files
          :examples $ []
          :schema $ quote $ Fn types/RawEdn (-> types/RawEdn)
          :tests $ [] $ %{} 'TestEntry (:name |preserves-three-legacy-formats)
            :code $ quote $ do
              let
                  input-text "|{} (:extra |keep) (:ir $ {} (:package |demo) (:files $ {} (|demo.main $ {} (:ns $ {} (:type :expr) (:data $ {} (0 $ {} (:type :leaf) (:text |name)))) (:defs $ {} (|main $ {} (:type :leaf) (:text |name))))))"
                  expected-text "|{} (:extra |keep) (:package |demo) (:files $ {} (|demo.main $ %{} 'FileEntry (:ns $ %{} 'CodeEntry (:doc |) (:code $ %{} 'Expr (:by nil) (:at nil) (:data $ {} (0 $ %{} 'Leaf (:by nil) (:at nil) (:text |name))))) (:defs $ {} (|main $ %{} 'CodeEntry (:doc |) (:code $ %{} 'Leaf (:by nil) (:at nil) (:text |name))))))"
                assert=
                  types/format-raw-edn $ .unwrap $ types/parse-raw-edn expected-text
                  parse-and-transform input-text transform-snapshot
              let
                  input-text "|{} (:files $ {} (|demo.main $ {} (:ns |namespace-data) (:defs $ {})))"
                  expected-text "|{} (:files $ {} (|demo.main $ %{} 'FileEntry (:ns |namespace-data) (:defs $ {})))"
                assert=
                  types/format-raw-edn $ .unwrap $ types/parse-raw-edn expected-text
                  parse-and-transform input-text transform-file-entry
              let
                  input-text "|{} (:files $ {} (|demo.main $ {} (:ns |namespace-data) (:extra |keep) (:defs $ {} (|main |definition-data))))"
                  expected-text "|{} (:files $ {} (|demo.main $ {} (:ns $ %{} 'CodeEntry (:doc |) (:code |namespace-data)) (:extra |keep) (:defs $ {} (|main $ %{} 'CodeEntry (:doc |) (:code |definition-data)))))"
                assert=
                  types/format-raw-edn $ .unwrap $ types/parse-raw-edn expected-text
                  parse-and-transform input-text transform-compact
            :tags $ #{} :unit
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.container
          :require (respo-ui.core :as ui)
            respo.core :refer $ defcomp defeffect <> >> div button textarea span input event-value
            respo.comp.space :refer $ space-x
            reel.comp.reel :refer $ comp-typed-reel
            app.config :refer $ dev?
            respo-ui.css :as css
            |copy-text-to-clipboard :default copy!
            reel.schema :as reel-schema
            app.types :as types
    'app.config $ %{} 'FileEntry
      :defs $ {}
        'dev? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def dev?
            = |dev $ .unwrap-or (get-env |mode) |release
          :examples $ []
          :schema $ quote Bool
        'site $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def site (app.types/SiteConfig :storage-key |workflow)
          :examples $ []
          :schema $ quote app.types/SiteConfig
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.config
    'app.main $ %{} 'FileEntry
      :defs $ {}
        '*reel $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *reel (typed/new-reel schema/store)
          :examples $ []
          :schema $ quote $ Ref (typed/State app.types/Op app.types/Store)
        'dispatch! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dispatch! (op)
            when config/dev? $ js/console.log |Dispatch: op
            reset! *reel $ match op
              (reel.typed/Control control) (typed/apply-control updater @*reel control)
              (app.types/Op action)
                typed/record-op updater @*reel action (generate-id!)
                  :timestamp $ shared/date-now-snapshot
            render-app!
            , &unit
          :examples $ []
          :schema $ quote $ Fn app.types/ResolvedOp (-> Unit) (:features :io :js-ffi :state)
        'dispatch-event! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dispatch-event! (op) (dispatch! op)
          :examples $ []
          :schema $ quote $ Fn app.types/Op (-> Unit) (:features :io :state)
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! ()
            println |Running_mode: $ if config/dev? |dev |release
            if config/dev? $ calcit.js/load-console-formatter!
            match
              browser/storage-get $ :storage-key config/site
              (:some raw)
                match (app.types/parse-raw-edn raw)
                  (:ok parsed)
                    match (app.types/decode-store parsed)
                      (:some stored)
                        dispatch! $ app.types/Op :hydrate-storage stored
                      (:none)
                        do (show-hud! |error |Invalid_saved_state) (raise |Invalid_saved_state)
                  (:err err)
                    do (show-hud! |error |Invalid_saved_state) (raise err)
              (:none) &unit
            render-app!
            listen-devtools! |k on-control!
            browser/set-before-unload! $ fn (event) (persist-storage!)
            browser/set-interval! persist-storage! 60000
            println |App_started.
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'mount-target $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def mount-target
            narrow-element $ .unwrap $ browser/query-selector |.app
          :examples $ []
          :schema $ quote respo.dom/DomElement
        'on-control! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-control! (control) (dispatch! control)
          :examples $ []
          :schema $ quote $ Fn typed/Control (-> Unit) (:features :io :state)
        'persist-storage! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn persist-storage! ()
            browser/storage-set! (:storage-key config/site)
              format-cirru-edn $ :store @*reel
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :js-ffi :state)
        'reload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reload! ()
            if (js-nullish? build-errors)
              do (clear-cache!)
                reset! *reel $ typed/refresh updater @*reel schema/store
                render-app!
                show-hud! |ok~ |Ok
              show-hud-js! |error build-errors
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-app! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-app! ()
            render-with! mount-target
              fn () $ comp-container @*reel on-control!
              , dispatch-event!
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'show-hud! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn show-hud! (kind message)
            let
                hud-fn! $ js-cast hud! $ Fn String String (-> Unit) (:features :io :js-ffi)
              hud-fn! kind message
          :examples $ []
          :schema $ quote $ Fn String String (-> Unit) (:features :io :js-ffi)
        'show-hud-js! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn show-hud-js! (kind message)
            let
                hud-fn! $ js-cast hud! $ Fn String JsObject (-> Unit) (:features :io :js-ffi)
              hud-fn! kind message
          :examples $ []
          :schema $ quote $ Fn String JsObject (-> Unit) (:features :io :js-ffi)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.main
          :require
            respo.core :refer $ render-with! clear-cache!
            app.comp.container :refer $ comp-container
            app.updater :refer $ updater
            app.schema :as schema
            reel.util :refer $ listen-devtools!
            app.config :as config
            |./calcit.build-errors :default build-errors
            |bottom-tip :default hud!
            reel.typed :as typed
            js-ffi.browser :as browser
            js-ffi.shared :as shared
            respo.ffi.browser :refer $ narrow-element
    'app.schema $ %{} 'FileEntry
      :defs $ {} $ 'store
        %{} 'CodeEntry (:doc |)
          :code $ quote $ def store
            app.types/Store :states ({}) :interacted? false
          :examples $ []
          :schema $ quote Store
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.schema
          :require $ app.types :refer $ Store
    'app.types $ %{} 'FileEntry
      :defs $ {}
        'EdnEntry $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct EdnEntry (:key RawEdn) (:val RawEdn)
          :examples $ []
          :schema $ quote StructDef
        'Op $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum Op
            :states (List respo.schema/CoordKey) app.types/State
            :hydrate-storage app.types/Store
            :interact
          :examples $ []
          :schema $ quote EnumDef
        'RawEdn $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum RawEdn (:nil) (:bool Bool) (:num Number) (:str String) (:tag String) (:sym String)
            :list $ List RawEdn
            :set $ List RawEdn
            :map $ List EdnEntry
            :record String $ List EdnEntry
            :tuple $ List RawEdn
            :enum String String $ List RawEdn
            :quote CirruNode
          :examples $ []
          :schema $ quote EnumDef
        'ResolvedOp $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion ResolvedOp app.types/Op reel.typed/Control
          :examples $ []
          :schema $ quote UnionDef
        'SiteConfig $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct SiteConfig (:storage-key String)
          :examples $ []
          :schema $ quote StructDef
        'State $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct State (:content String)
            :next-data $ Option String
          :examples $ []
          :schema $ quote StructDef
        'Store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Store (:states respo.schema/States) (:interacted? Bool)
          :examples $ []
          :schema $ quote StructDef
        'decode-edn-list $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-edn-list (items)
            let
                init $ Result :ok $ []
              foldl items init $ fn (acc item)
                match acc
                  (:err msg) (Result :err msg)
                  (:ok out)
                    if (edn-comment? item) (Result :ok out)
                      match (decode-edn-node item)
                        (:err msg) (Result :err msg)
                        (:ok v)
                          Result :ok $ .append out v
          :examples $ []
          :schema $ quote $ Fn (List CirruNode)
            -> $ Result (List RawEdn) String
        'decode-edn-node $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-edn-node (node)
            match node
              (String leaf)
                cond
                    = leaf |nil
                    Result :ok $ RawEdn :nil
                  (= leaf |true)
                    Result :ok $ RawEdn :bool true
                  (= leaf |false)
                    Result :ok $ RawEdn :bool false
                  (.starts-with? leaf ||)
                    Result :ok $ RawEdn :str $ .slice leaf 1
                  (.starts-with? leaf |:)
                    Result :ok $ RawEdn :tag $ .slice leaf 1
                  (.starts-with? leaf |')
                    Result :ok $ RawEdn :sym $ .slice leaf 1
                  true $ match (parse-float leaf)
                    (:ok n)
                      Result :ok $ RawEdn :num n
                    (:err _)
                      Result :err $ str "|Unknown Cirru EDN token: " leaf
              (List xs)
                match (.first xs)
                  (:none) (Result :err "|Empty Cirru EDN list")
                  (:some head)
                    match head
                      (List _) (Result :err "|Expected operator leaf in Cirru EDN")
                      (String op)
                        cond
                            = op |do
                            let
                                body $ .filter (.slice xs 1)
                                  fn (item)
                                    not $ edn-comment? item
                              if
                                = (.len body) 1
                                decode-edn-node $ .unwrap $ .get body 0
                                Result :err "|do expects 1 expression"
                          (= op |quote)
                            if
                              = (.len xs) 2
                              Result :ok $ RawEdn :quote $ .unwrap (.get xs 1)
                              Result :err "|quote expects 1 argument"
                          (= op |[])
                            match
                              decode-edn-list $ .slice xs 1
                              (:ok out)
                                Result :ok $ RawEdn :list out
                              (:err msg) (Result :err msg)
                          (= op |#{})
                            match
                              decode-edn-list $ .slice xs 1
                              (:ok out)
                                Result :ok $ RawEdn :set out
                              (:err msg) (Result :err msg)
                          (= op |{})
                            match
                              decode-edn-pairs $ .slice xs 1
                              (:ok out)
                                Result :ok $ RawEdn :map out
                              (:err msg) (Result :err msg)
                          (= op |%{})
                            if
                              >= (.len xs) 2
                              match
                                edn-name-text $ .unwrap $ .get xs 1
                                (:err msg) (Result :err msg)
                                (:ok rec-name)
                                  match
                                    decode-edn-pairs $ .slice xs 2
                                    (:ok out)
                                      Result :ok $ RawEdn :record rec-name out
                                    (:err msg) (Result :err msg)
                              Result :err "|%{} expects record name"
                          (= op |::)
                            match
                              decode-edn-list $ .slice xs 1
                              (:ok out)
                                Result :ok $ RawEdn :tuple out
                              (:err msg) (Result :err msg)
                          (= op |%::)
                            if
                              >= (.len xs) 3
                              match
                                edn-name-text $ .unwrap $ .get xs 1
                                (:err msg) (Result :err msg)
                                (:ok enum-name)
                                  match
                                    edn-name-text $ .unwrap $ .get xs 2
                                    (:err msg) (Result :err msg)
                                    (:ok tag-name)
                                      match
                                        decode-edn-list $ .slice xs 3
                                        (:ok out)
                                          Result :ok $ RawEdn :enum enum-name tag-name out
                                        (:err msg) (Result :err msg)
                              Result :err "|%:: expects enum name and variant"
                          (= op |buf)
                            Result :ok $ RawEdn :list $ []
                          true $ Result :err $ str "|Unknown Cirru EDN operator: " op
          :examples $ []
          :schema $ quote $ Fn CirruNode
            -> $ Result RawEdn String
        'decode-edn-pairs $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-edn-pairs (items)
            let
                init $ Result :ok $ []
              foldl items init $ fn (acc item)
                match acc
                  (:err msg) (Result :err msg)
                  (:ok out)
                    if (edn-comment? item) (Result :ok out)
                      match item
                        (String _) (Result :err "|Expected map entry pair")
                        (List pair)
                          if
                            = (.len pair) 2
                            match
                              decode-edn-node $ .unwrap $ .get pair 0
                              (:err msg) (Result :err msg)
                              (:ok k)
                                match
                                  decode-edn-node $ .unwrap $ .get pair 1
                                  (:err msg) (Result :err msg)
                                  (:ok v)
                                    Result :ok $ .append out $ EdnEntry :key k :val v
                            Result :err "|Expected 2-element map entry pair"
          :examples $ []
          :schema $ quote $ Fn (List CirruNode)
            -> $ Result (List EdnEntry) String
        'decode-state $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-state (value)
            let
                entries? $ match value
                  (:map entries) (Some entries)
                  (:record name entries)
                    if (= name |State) (Some entries) None
                  _ None
              match entries?
                (:none) None
                (:some entries)
                  match
                    entries-get entries $ RawEdn :tag |content
                    (:some content-raw)
                      match content-raw
                        (:str content)
                          match
                            entries-get entries $ RawEdn :tag |next-data
                            (:none)
                              Some $ State :content content :next-data None
                            (:some next-raw)
                              match next-raw
                                (:nil)
                                  Some $ State :content content :next-data None
                                (:str text)
                                  Some $ State :content content :next-data $ Some text
                                (:enum enum-name tag-name items)
                                  if (= enum-name |Option)
                                    cond
                                        and (= tag-name |none)
                                          = (.len items) 0
                                        Some $ State :content content :next-data None
                                      (and (= tag-name |some) (= (.len items) 1))
                                        match
                                          .unwrap $ .get items 0
                                          (:str text)
                                            Some $ State :content content :next-data $ Some text
                                          _ None
                                      true None
                                    , None
                                _ None
                        _ None
                    (:none) None
          :examples $ []
          :schema $ quote $ Fn RawEdn
            -> $ Option State
        'decode-store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-store (data)
            let
                entries? $ match data
                  (:map entries) (Some entries)
                  (:record name entries)
                    if (= name |Store) (Some entries) None
                  _ None
              match entries?
                (:none) None
                (:some entries)
                  match
                    entries-get entries $ RawEdn :tag |states
                    (:none) None
                    (:some states-raw)
                      match states-raw
                        (:map state-entries)
                          let
                              cursor-valid? $ match
                                entries-get state-entries $ RawEdn :tag |cursor
                                (:none) true
                                (:some cursor-raw)
                                  match cursor-raw
                                    (:list items)
                                      foldl items true $ fn (ok item)
                                        if ok
                                          match item
                                            (:tag _) true
                                            (:str _) true
                                            (:num _) true
                                            _ false
                                          , false
                                    _ false
                              data-valid? $ match
                                entries-get state-entries $ RawEdn :tag |data
                                (:none) true
                                (:some data-raw)
                                  .some? $ decode-state data-raw
                            if (and cursor-valid? data-valid?)
                              match (raw-edn->state-value states-raw)
                                (:some sv)
                                  match sv
                                    (Map checked-states)
                                      Some $ Store :states checked-states :interacted? false
                                    _ None
                                (:none) None
                              , None
                        _ None
          :examples $ []
          :schema $ quote $ Fn RawEdn
            -> $ Option Store
          :tests $ []
            %{} 'TestEntry (:name |serialized-state-roundtrip)
              :code $ quote $ let
                  raw $ .unwrap $ parse-raw-edn
                    format-cirru-edn $ {} $ :states
                      {}
                        :cursor $ []
                        :data $ State :content "|0321合成🐈" :next-data None
                        :extra |keep
                match (decode-store raw)
                  (:some restored)
                    do
                      assert=
                        Some $ State :content "|0321合成🐈" :next-data None
                        state-from-value $ .unwrap $ get (:states restored) :data
                      assert= ([])
                        .unwrap $ get (:states restored) :cursor
                      assert= |keep $ .unwrap $ get (:states restored) :extra
                  (:none) (raise |Serialized-State-must-restore)
              :tags $ #{} :unit
            %{} 'TestEntry (:name |typed-inputs)
              :code $ quote $ let
                  state-raw $ RawEdn :record |State $ []
                    EdnEntry :key (RawEdn :tag |content) :val $ RawEdn :str |test
                    EdnEntry :key (RawEdn :tag |next-data) :val $ RawEdn :nil
                  store-raw $ RawEdn :map $ []
                    EdnEntry :key (RawEdn :tag |states) :val $ RawEdn :map $ []
                      EdnEntry :key (RawEdn :tag |data) :val state-raw
                  expected-state $ State :content |test :next-data None
                  expected-states $ {} $ :data (state->value expected-state)
                assert= (Some expected-state) (decode-state state-raw)
                assert=
                  Some $ Store :states expected-states :interacted? false
                  decode-store store-raw
              :tags $ #{} :unit
        'edn-comment? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn edn-comment? (node)
            match node
              (String _) false
              (List xs)
                match (.first xs)
                  (:some head)
                    match head
                      (String s) (= s |;)
                      (List _) false
                  (:none) false
          :examples $ []
          :schema $ quote $ Fn CirruNode (-> Bool)
        'edn-name-text $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn edn-name-text (node)
            match node
              (String s)
                cond
                    .starts-with? s |'
                    Result :ok $ .slice s 1
                  (.starts-with? s |:)
                    Result :ok $ .slice s 1
                  (.starts-with? s ||)
                    Result :ok $ .slice s 1
                  true $ Result :ok s
              (List _) (Result :err "|Expected name leaf")
          :examples $ []
          :schema $ quote $ Fn CirruNode
            -> $ Result String String
        'entries-assoc $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn entries-assoc (entries target-key value)
            let
                found? $ .some? $ entries-get entries target-key
                updated $ map entries $ fn (entry)
                  if
                    = (:key entry) target-key
                    EdnEntry :key target-key :val value
                    , entry
              if found? updated $ .append entries $ EdnEntry :key target-key :val value
          :examples $ []
          :schema $ quote $ Fn (List EdnEntry) RawEdn RawEdn
            -> $ List EdnEntry
        'entries-dissoc $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn entries-dissoc (entries target-key)
            .filter entries $ fn (entry)
              not= (:key entry) target-key
          :examples $ []
          :schema $ quote $ Fn (List EdnEntry) RawEdn
            -> $ List EdnEntry
        'entries-get $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn entries-get (entries target-key)
            let
                init None
              foldl entries init $ fn (acc entry)
                if
                  = (:key entry) target-key
                  Some $ :val entry
                  , acc
          :examples $ []
          :schema $ quote $ Fn (List EdnEntry) RawEdn
            -> $ Option RawEdn
        'format-raw-edn $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn format-raw-edn (value)
            format-cirru
              [] $ raw-edn->cirru value
              , true
          :examples $ []
          :schema $ quote $ Fn RawEdn (-> String)
        'parse-raw-edn $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-raw-edn (text)
            match (try-parse-cirru-list text)
              (:err msg) (Result :err msg)
              (:ok nodes)
                let
                    forms $ .filter nodes $ fn (node)
                      not $ edn-comment? node
                  if
                    = (.len forms) 1
                    decode-edn-node $ .unwrap $ .get forms 0
                    Result :err "|Expected single Cirru EDN expression"
          :examples $ []
          :schema $ quote $ Fn String
            -> $ Result RawEdn String
        'raw-edn->cirru $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn raw-edn->cirru (value)
            match value
              (:nil) |nil
              (:bool b) (if b |true |false)
              (:num n) (str n)
              (:str s) (str || s)
              (:tag s) (str |: s)
              (:sym s) (str |' s)
              (:list items)
                .prepend (map items raw-edn->cirru) |[]
              (:set items)
                .prepend (map items raw-edn->cirru) |#{}
              (:map entries)
                .prepend
                  map entries $ fn (entry)
                    assert-type
                      []
                        raw-edn->cirru $ :key entry
                        raw-edn->cirru $ :val entry
                      , CirruNode
                  , |{}
              (:record name entries)
                .prepend
                  .prepend
                    map entries $ fn (entry)
                      assert-type
                        []
                          raw-edn->cirru $ :key entry
                          raw-edn->cirru $ :val entry
                        , CirruNode
                    str |' name
                  , |%{}
              (:tuple items)
                .prepend (map items raw-edn->cirru) |::
              (:enum enum-name tag-name items)
                .prepend
                  .prepend
                    .prepend (map items raw-edn->cirru) (str |' tag-name)
                    str |' enum-name
                  , |%::
              (:quote node) ([] |quote node)
          :examples $ []
          :schema $ quote $ Fn RawEdn (-> CirruNode)
        'raw-edn->state-value $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn raw-edn->state-value (value)
            match value
              (:nil) (Some None)
              (:bool b) (Some b)
              (:num n) (Some n)
              (:str s) (Some s)
              (:tag s)
                Some $ to-tag s
              (:sym s)
                Some $ turn-symbol s
              (:list items)
                let
                    init $ Some $ []
                  foldl items init $ fn (acc item)
                    match acc
                      (:none) None
                      (:some out)
                        match (raw-edn->state-value item)
                          (:some converted)
                            Some $ .append out converted
                          (:none) None
              (:set items)
                let
                    init $ Some $ #{}
                  foldl items init $ fn (acc item)
                    match acc
                      (:none) None
                      (:some out)
                        match (raw-edn->state-value item)
                          (:some converted)
                            Some $ include out converted
                          (:none) None
              (:map entries)
                let
                    init $ Some $ {}
                  foldl entries init $ fn (acc entry)
                    match acc
                      (:none) None
                      (:some out)
                        match
                          raw-edn->state-value $ :key entry
                          (:none) None
                          (:some k)
                            match
                              raw-edn->state-value $ :val entry
                              (:none) None
                              (:some v)
                                Some $ assoc out k v
              (:record name entries)
                if (= name |State)
                  match (decode-state value)
                    (:some st)
                      Some $ state->value st
                    (:none) None
                  , None
              (:enum enum-name tag-name items)
                if (= enum-name |Option)
                  cond
                      and (= tag-name |none)
                        = (.len items) 0
                      Some None
                    (and (= tag-name |some) (= (.len items) 1))
                      match
                        raw-edn->state-value $ .unwrap $ .get items 0
                        (:some inner)
                          Some $ Some inner
                        (:none) None
                    true None
                  , None
              _ None
          :examples $ []
          :schema $ quote $ Fn RawEdn
            -> $ Option respo.schema/StateValue
        'state->value $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn state->value (s)
            let
                base $ {} $ :content (:content s)
              match (:next-data s)
                (:some text) (assoc base :next-data text)
                (:none) base
          :examples $ []
          :schema $ quote $ Fn State (-> respo.schema/States)
        'state-from-value $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn state-from-value (value)
            match value
              (Map m)
                match (get m :content)
                  (:some content-v)
                    match content-v
                      (String content)
                        let
                            next-data $ match (get m :next-data)
                              (:some next-v)
                                match next-v
                                  (String text) (Some text)
                                  _ None
                              (:none) None
                          Some $ State :content content :next-data next-data
                      _ None
                  (:none) None
              _ None
          :examples $ []
          :schema $ quote $ Fn respo.schema/StateValue
            -> $ Option State
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.types
    'app.updater $ %{} 'FileEntry
      :defs $ {} $ 'updater
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defn updater (store op op-id op-time)
            match op
              (:states cursor s)
                let
                    next-tree $ update-state-tree (:states store) cursor $ app.types/state->value s
                  assoc store :states $ match next-tree
                    (Map checked) checked
                    _ $ raise "|Expected map state tree"
              (:hydrate-storage data) data
              (:interact) (assoc store :interacted? true)
          :examples $ []
          :schema $ quote $ Fn app.types/Store app.types/Op String Number (-> app.types/Store)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater
          :require $ respo.cursor :refer $ update-state-tree
