import { randomUUID } from "node:crypto";

export class DemoJob {
  constructor(message, jobId = randomUUID()) {
    if (typeof message !== "string" || !message.trim() || message.length > 200) {
      throw new Error("Send a message of 1 to 200 characters");
    }
    this.message = message;
    this.jobId = jobId;
  }

  static fromPayload(payload) {
    const { job_class, job_id, arguments: args } = payload ?? {};
    if (job_class !== "DemoJob" || typeof job_id !== "string" || !job_id ||
        !Array.isArray(args) || args.length !== 1) {
      throw new Error("Expected a DemoJob payload");
    }
    return new DemoJob(args[0], job_id);
  }

  serialize() {
    return { job_class: "DemoJob", job_id: this.jobId, arguments: [this.message] };
  }

  perform() {
    console.log(`Worker completed job ${this.jobId}: ${JSON.stringify(this.message)}`);
  }
}
