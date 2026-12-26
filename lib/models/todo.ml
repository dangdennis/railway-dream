let to_json (id, title, completed) =
  `Assoc
    [
      ("id", `Int id); ("title", `String title); ("completed", `Bool completed);
    ]

let parse_title body =
  try
    match Yojson.Safe.from_string body with
    | `Assoc fields -> (
        match List.assoc_opt "title" fields with
        | Some (`String title) when String.trim title <> "" -> Some title
        | _ -> None)
    | _ -> None
  with Yojson.Json_error _ -> None
