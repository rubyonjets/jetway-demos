"use server";

import { revalidatePath } from "next/cache";
import { deleteTask, insertTask, updateTask } from "../lib/tasks.js";

export async function create(formData) {
  await insertTask(titleFrom(formData));
  revalidatePath("/");
}

export async function update(formData) {
  await updateTask(idFrom(formData), titleFrom(formData), formData.has("completed"));
  revalidatePath("/");
}

export async function remove(formData) {
  await deleteTask(idFrom(formData));
  revalidatePath("/");
}

function titleFrom(formData) {
  const title = formData.get("title");
  if (typeof title !== "string" || !title.trim() || Array.from(title.trim()).length > 120) {
    throw new Error("Use a task title of 1 to 120 characters");
  }
  return title.trim();
}

function idFrom(formData) {
  const id = formData.get("id");
  if (typeof id !== "string" || !/^[1-9][0-9]*$/.test(id) || Number(id) > 2147483647) {
    throw new Error("Use a valid task ID");
  }
  return Number(id);
}
