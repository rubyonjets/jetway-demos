import { connection } from "next/server";
import { listTasks } from "../lib/tasks.js";
import { create, remove, update } from "./actions.js";

export default async function TasksPage() {
  await connection();
  const tasks = await listTasks();

  return (
    <main>
      <h1>Tasks</h1>
      <form className="new-task" action={create}>
        <label>
          New task
          <input name="title" maxLength={120} required />
        </label>
        <button type="submit">Add task</button>
      </form>

      {tasks.length === 0 && <p>No tasks yet.</p>}
      <ul className="tasks">
        {tasks.map((task) => (
          <li key={task.id}>
            <form className="edit-task" aria-label={`Edit task ${task.id}`} action={update}>
              <input type="hidden" name="id" value={task.id} />
              <label>
                Title
                <input name="title" defaultValue={task.title} maxLength={120} required />
              </label>
              <label className="completed">
                <input type="checkbox" name="completed" defaultChecked={task.completed} />
                Complete
              </label>
              <button type="submit">Save</button>
            </form>
            <form action={remove}>
              <input type="hidden" name="id" value={task.id} />
              <button type="submit" className="delete" aria-label={`Delete ${task.title}`}>Delete</button>
            </form>
          </li>
        ))}
      </ul>
    </main>
  );
}
