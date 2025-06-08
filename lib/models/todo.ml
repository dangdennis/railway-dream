open Yojson.Safe.Util

type t = {
  id: int option;
  title: string;
  completed: bool;
} [@@deriving yojson]

let create_table_query = {|
  CREATE TABLE IF NOT EXISTS todos (
    id SERIAL PRIMARY KEY,
    title TEXT NOT NULL,
    completed BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
  );
|}

let insert_query = 
  Caqti_request.create_one
    ~oneshot:true
    Caqti_type.(t2 string bool)
    Caqti_type.int
    "INSERT INTO todos (title, completed) VALUES (?, ?) RETURNING id"

let select_all_query =
  Caqti_request.collect
    ~oneshot:true
    Caqti_type.unit
    Caqti_type.(t3 int string bool)
    "SELECT id, title, completed FROM todos ORDER BY id"

let delete_query =
  Caqti_request.exec
    ~oneshot:true
    Caqti_type.int
    "DELETE FROM todos WHERE id = ?"

let from_db_row (id, title, completed) = 
  { id = Some id; title; completed }

let to_json todo = 
  `Assoc [
    ("id", match todo.id with Some id -> `Int id | None -> `Null);
    ("title", `String todo.title);
    ("completed", `Bool todo.completed);
  ]

let from_json json =
  let id = json |> member "id" |> to_int_option in
  let title = json |> member "title" |> to_string in
  let completed = json |> member "completed" |> to_bool_option |> Option.value ~default:false in
  { id; title; completed }