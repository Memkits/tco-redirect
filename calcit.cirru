
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |app
  :entries $ {} $ :default
    {} (:init-fn 'app.main/main!) (:reload-fn 'app.main/reload!) (:target :node)
      :modules $ []
  :files $ {} $ 'app.main
    %{} 'FileEntry
      :defs $ {}
        'Axios $ %{} 'CodeEntry
          :code $ quote $ deftrait Axios
            .get $ Fn Axios String JsObject $ -> app.main/PendingResponse
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :node)
          :schema $ quote Trait
        'Headers $ %{} 'CodeEntry
          :code $ quote $ deftrait Headers
            :location $ JsNullish String
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :node)
          :schema $ quote Trait
        'MappedResponse $ %{} 'CodeEntry
          :code $ quote $ deftrait MappedResponse
            .catch $ Fn MappedResponse
              Fn JsValue $ -> $ Map Tag (JsNullish app.main/RedirectField)
              -> js-ffi.shared/PromiseHost
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :node)
          :schema $ quote Trait
        'PendingResponse $ %{} 'CodeEntry
          :code $ quote $ deftrait PendingResponse
            .then $ Fn PendingResponse
              Fn app.main/Response $ -> $ Map Tag (JsNullish app.main/RedirectField)
              -> app.main/MappedResponse
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :node)
          :schema $ quote Trait
        'RedirectField $ %{} 'CodeEntry
          :code $ quote $ defunion RedirectField Number String (Map Tag String)
          :schema $ quote UnionDef
        'Response $ %{} 'CodeEntry
          :code $ quote $ deftrait Response (:headers 'app.main/Headers)
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :node)
          :schema $ quote Trait
        'main! $ %{} 'CodeEntry
          :code $ quote $ defn main! ()
            skir/create-server! on-request! $ Some $ {} (:port 11029)
          :schema $ quote $ Fn (-> js-ffi.node/NodeServerHost) (:features :io :js-ffi :state)
        'on-request! $ %{} 'CodeEntry
          :code $ quote $ defn on-request! (req res)
            match
              get (:query req) |url
              (:some value)
                let
                    url $ decode-map-as value 'String
                    client $ js-cast axios 'app.main/Axios
                    options $ js-object (:maxRedirects 0)
                      :validateStatus $ fn (status)
                        fn-type $ Fn Number $ -> Bool
                        and (>= status 200) (< status 500)
                    pending $ client .get url options
                    mapped $ pending .then $ fn (response)
                      fn-type $ Fn Response
                        -> $ Map Tag $ JsNullish RedirectField
                        :features :js-ffi
                      let
                          location $ .-location $ .-headers response
                        {} (:code 302) (:message |OK)
                          :headers $ {} $ :location
                            .unwrap-or (js-nullish->option location) |
                  mapped .catch $ fn (err)
                    fn-type $ Fn JsValue
                      -> $ Map Tag $ JsNullish RedirectField
                      :features :js-ffi
                    let
                        message $ js-ffi.contract/expect-string |Axios-rejection $ js/String err
                      println |failed message
                      {} (:code 500) (:message "|Fetch failed")
                        :headers $ {} $ :Content-Type |text/plain
                        :body $ {} (:message "|Fetch Failed") (:body message)
              (:none)
                js-cast
                  js/Promise.resolve $ {} (:code 400) (:message "|No URL provided")
                    :headers $ {} $ :Content-Type |text/plain
                    :body $ {} $ :message "|No URL provided"
                  , 'js-ffi.shared/PromiseHost
          :schema $ quote $ Fn skir.schema/Request js-ffi.node/NodeServerResponseHost (-> js-ffi.shared/PromiseHost) (:features :io :js-ffi)
        'reload! $ %{} 'CodeEntry
          :code $ quote $ defn reload! () (println "|nothing yet") &unit
          :schema $ quote $ Fn (-> Unit) (:features :io)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.main $ :require (skir.core :as skir) (|axios :default axios)
