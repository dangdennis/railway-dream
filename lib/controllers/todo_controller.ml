module Todo = Models.Todo
module Service = Services.Todo_service

let ( let* ) = Lwt.bind
let json ?status value = Dream.json ?status (Yojson.Safe.to_string value)

let bad_request message =
  json ~status:`Bad_Request (`Assoc [ ("error", `String message) ])

let query request operation respond =
  let* result = Dream.sql request operation in
  match result with
  | Ok value -> respond value
  | Error err ->
      Dream.error (fun log ->
          log "Todo query failed: %s" (Caqti.Error.show err));
      json ~status:`Internal_Server_Error
        (`Assoc [ ("error", `String "Database error") ])

let list request =
  query request Service.list @@ fun todos ->
  json (`List (List.map Todo.to_json todos))

let create request =
  let* body = Dream.body request in
  match Todo.parse_title body with
  | None -> bad_request "Expected a non-empty string title"
  | Some title ->
      query request (Service.create title) @@ fun todo ->
      json ~status:`Created (Todo.to_json todo)

let delete request =
  match int_of_string_opt (Dream.param request "id") with
  | Some id when id > 0 && id <= 2147483647 ->
      query request (Service.remove id) @@ fun () ->
      Dream.respond ~status:`No_Content ""
  | _ -> bad_request "Invalid todo ID"
