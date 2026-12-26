open Caqti.Templater

let todo = T.(t3 int string bool)

let insert =
  static
    T.(string -->! todo)
    "INSERT INTO todos (title) VALUES (?) RETURNING id, title, completed"

let select_all =
  static T.(unit -->* todo) "SELECT id, title, completed FROM todos ORDER BY id"

let delete = static T.(int -->. unit) "DELETE FROM todos WHERE id = ?"
let create title (module Db : Caqti_lwt.CONNECTION) = Db.find insert title
let list (module Db : Caqti_lwt.CONNECTION) = Db.collect_list select_all ()
let remove id (module Db : Caqti_lwt.CONNECTION) = Db.exec delete id
