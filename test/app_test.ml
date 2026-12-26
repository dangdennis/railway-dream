let check meth target body status =
  let response =
    Dream.test App.routes (Dream.request ~method_:meth ~target body)
  in
  assert (Dream.status response = status);
  Lwt_main.run (Dream.body response)

let () =
  assert (App.port None = 8080);
  assert (App.port (Some "9090") = 9090);
  assert (App.port (Some "65536") = 8080);
  assert (App.port (Some "0") = 8080);
  assert (App.port (Some "invalid") = 8080);
  assert (String.length (check `GET "/" "" `OK) > 0);
  List.iter
    (fun body -> ignore (check `POST "/todos" body `Bad_Request))
    [ "{"; "{}"; "[]"; {|{"title":42}|}; {|{"title":"  "}|} ];
  List.iter
    (fun id -> ignore (check `DELETE ("/todos/" ^ id) "" `Bad_Request))
    [ "invalid"; "-1"; "2147483648" ]
