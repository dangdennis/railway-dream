open Eio.Std

let greet who =
  let open Dream_html in
  let open HTML in
  html []
    [
      head []
        [
          script [ src "https://cdn.tailwindcss.com" ] "";
          script [ src "https://unpkg.com/htmx.org@1.9.9" ] "";
        ];
      body
        [ class_ "bg-black p-2" ]
        [
          div
            [ string_attr "hx-get" "/hi" ]
            [
              p
                [ id "greet-%s" who; class_ "text-white" ]
                [ txt "Hello, %s!" who ];
            ];
        ];
    ]

let get_port () =
  match Sys.getenv_opt "PORT" with
  | Some port_string -> (
      try int_of_string port_string
      with Failure _ ->
        Printf.eprintf "Warning: Invalid PORT value, defaulting to 8080.\n";
        8080)
  | None ->
      Printf.eprintf
        "Warning: PORT environment variable not set, defaulting to 8080.\n";
      8080

let run () =
  Eio_main.run @@ fun env ->
  
  (* Run database migrations on startup *)
  (match Database.Migration.run_migrations ~env with
  | Ok () -> Printf.printf "Database ready\n"
  | Error err -> 
      Printf.eprintf "Failed to setup database: %s\n" (Caqti_error.show err);
      exit 1);

  Dream.run ~interface:"0.0.0.0" ~port:(get_port ())
  @@ Dream.logger
  @@ Dream.router
       [
         Dream.get "/" (fun _ ->
             Dream.html (greet "World" |> Dream_html.to_string));
         
         (* Todo API routes *)
         Dream.get "/todos" (Controllers.Todo_controller.TodoController.get_todos env);
         Dream.post "/todos" (Controllers.Todo_controller.TodoController.create_todo env);
         Dream.delete "/todos/:id" (Controllers.Todo_controller.TodoController.delete_todo env);
       ]
