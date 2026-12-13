import { DemoJob } from "./demo-job.mjs";

export const scheduledJobs = new Map([
  ["demo_tick", (scheduledAt) => new DemoJob(`Scheduled demo_tick at ${scheduledAt}`).perform()],
]);
