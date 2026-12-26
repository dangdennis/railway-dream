let url () =
  match Sys.getenv_opt "DATABASE_URL" with
  | Some url -> url
  | None -> "postgresql://postgres:postgres@localhost:55432/postgres"

let migrate url =
  let open Caqti.Templater in
  let create_table =
    static
      T.(unit -->. unit)
      {|CREATE TABLE IF NOT EXISTS todos (
          id SERIAL PRIMARY KEY,
          title TEXT NOT NULL,
          completed BOOLEAN NOT NULL DEFAULT FALSE,
          created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )|}
  in
  let result =
    Caqti_lwt_unix.with_connection (Uri.of_string url) (fun (module Db) ->
        Db.exec create_table ())
    |> Lwt_main.run
  in
  match result with
  | Ok () -> ()
  | Error err ->
      Printf.eprintf "Database setup failed: %s\n" (Caqti.Error.show err);
      exit 1
