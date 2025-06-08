open Eio.Std

module Connection = struct
  type t = (module Caqti_eio.CONNECTION)

  let get_database_url () =
    match Sys.getenv_opt "DATABASE_URL" with
    | Some url -> url
    | None -> "postgresql://localhost:5432/railway_dream"

  let create ~env =
    let url = get_database_url () in
    match Caqti_eio.connect ~env (Uri.of_string url) with
    | Ok connection -> connection
    | Error err -> 
        Printf.eprintf "Database connection failed: %s\n" (Caqti_error.show err);
        failwith "Failed to connect to database"

  let with_connection ~env f =
    let (module Db : Caqti_eio.CONNECTION) = create ~env in
    Eio.Switch.run @@ fun sw ->
    f (module Db : Caqti_eio.CONNECTION)
end

module Migration = struct
  let create_table_request = 
    Caqti_request.exec
      ~oneshot:true
      Caqti_type.unit
      Models.Todo.create_table_query

  let run_migrations ~env =
    Connection.with_connection ~env @@ fun (module Db : Caqti_eio.CONNECTION) ->
    let* result = Db.exec create_table_request () in
    match result with
    | Ok () -> 
        Printf.printf "Database migrations completed successfully\n";
        Ok ()
    | Error err -> 
        Printf.eprintf "Migration failed: %s\n" (Caqti_error.show err);
        Error err
end