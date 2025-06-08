open Eio.Std

module TodoService = struct
  
  let create_todo ~env ~title =
    Database.Connection.with_connection ~env @@ fun (module Db : Caqti_eio.CONNECTION) ->
    let* result = Db.find Models.Todo.insert_query (title, false) in
    match result with
    | Ok id -> Ok { Models.Todo.id = Some id; title; completed = false }
    | Error err -> Error err

  let get_all_todos ~env =
    Database.Connection.with_connection ~env @@ fun (module Db : Caqti_eio.CONNECTION) ->
    let* result = Db.collect_list Models.Todo.select_all_query () in
    match result with
    | Ok rows -> Ok (List.map Models.Todo.from_db_row rows)
    | Error err -> Error err

  let delete_todo ~env ~id =
    Database.Connection.with_connection ~env @@ fun (module Db : Caqti_eio.CONNECTION) ->
    let* result = Db.exec Models.Todo.delete_query id in
    match result with
    | Ok () -> Ok ()
    | Error err -> Error err

end