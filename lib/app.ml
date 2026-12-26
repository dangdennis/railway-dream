let home _ =
  Dream.html
    {|<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Railway Dream</title>
  <style>body { background: black; color: white; font-family: system-ui } a { color: inherit }</style>
</head>
<body><p>Hello, World!</p><a href="/todos">View todos</a></body>
</html>|}

let routes =
  let module Todos = Controllers.Todo_controller in
  Dream.router
    [
      Dream.get "/" home;
      Dream.get "/todos" Todos.list;
      Dream.post "/todos" Todos.create;
      Dream.delete "/todos/:id" Todos.delete;
    ]

let port = function
  | None -> 8080
  | Some value -> (
      match int_of_string_opt value with
      | Some n when n > 0 && n <= 65535 -> n
      | _ ->
          prerr_endline "Invalid PORT, defaulting to 8080";
          8080)

let run () =
  let url = Database.url () in
  Database.migrate url;
  Dream.run ~interface:"0.0.0.0" ~port:(port (Sys.getenv_opt "PORT"))
  @@ Dream.logger @@ Dream.sql_pool url @@ routes
