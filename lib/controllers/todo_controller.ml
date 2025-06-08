module TodoController = struct

  let get_todos env request =
    let body = Dream.body request in
    match Services.Todo_service.TodoService.get_all_todos ~env with
    | Ok todos ->
        let json_todos = List.map Models.Todo.to_json todos in
        let response_json = `List json_todos in
        Dream.json (Yojson.Safe.to_string response_json)
    | Error err ->
        Dream.json ~status:`Internal_Server_Error 
          (Yojson.Safe.to_string (`Assoc [("error", `String (Caqti_error.show err))]))

  let create_todo env request =
    let body = Dream.body request in
    try
      let json = Yojson.Safe.from_string body in
      let todo_data = Models.Todo.from_json json in
      match Services.Todo_service.TodoService.create_todo ~env ~title:todo_data.title with
      | Ok todo ->
          let response_json = Models.Todo.to_json todo in
          Dream.json ~status:`Created (Yojson.Safe.to_string response_json)
      | Error err ->
          Dream.json ~status:`Internal_Server_Error 
            (Yojson.Safe.to_string (`Assoc [("error", `String (Caqti_error.show err))]))
    with
    | Yojson.Json_error msg ->
        Dream.json ~status:`Bad_Request 
          (Yojson.Safe.to_string (`Assoc [("error", `String ("Invalid JSON: " ^ msg))]))
    | exn ->
        Dream.json ~status:`Internal_Server_Error 
          (Yojson.Safe.to_string (`Assoc [("error", `String (Printexc.to_string exn))]))

  let delete_todo env request =
    match Dream.param request "id" with
    | id_str ->
        (try
          let id = int_of_string id_str in
          match Services.Todo_service.TodoService.delete_todo ~env ~id with
          | Ok () ->
              Dream.json ~status:`No_Content "{}"
          | Error err ->
              Dream.json ~status:`Internal_Server_Error 
                (Yojson.Safe.to_string (`Assoc [("error", `String (Caqti_error.show err))]))
        with
        | Failure _ ->
            Dream.json ~status:`Bad_Request 
              (Yojson.Safe.to_string (`Assoc [("error", `String "Invalid todo ID")]))
        | exn ->
            Dream.json ~status:`Internal_Server_Error 
              (Yojson.Safe.to_string (`Assoc [("error", `String (Printexc.to_string exn))])))

end