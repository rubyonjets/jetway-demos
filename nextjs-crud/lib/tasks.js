import "server-only";
import pg from "pg";

let pool;

function database() {
  const connectionString = process.env.DATABASE_URL;
  if (!connectionString) throw new Error("Set DATABASE_URL before starting the CRUD demo");
  pool ??= new pg.Pool({ connectionString, max: 2 });
  return pool;
}

export async function listTasks() {
  const { rows } = await database().query("SELECT id, title, completed FROM tasks ORDER BY id");
  return rows;
}

export async function insertTask(title) {
  await database().query("INSERT INTO tasks (title) VALUES ($1)", [title]);
}

export async function updateTask(id, title, completed) {
  await database().query(
    "UPDATE tasks SET title = $1, completed = $2 WHERE id = $3",
    [title, completed, id],
  );
}

export async function deleteTask(id) {
  await database().query("DELETE FROM tasks WHERE id = $1", [id]);
}

export async function checkDatabase() {
  await database().query("SELECT 1 FROM tasks LIMIT 1");
}
