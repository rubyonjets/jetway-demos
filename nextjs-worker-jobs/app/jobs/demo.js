export default class DemoJob {
  constructor({ jobId }) {
    this.jobId = jobId;
  }

  perform(message) {
    console.log(`Worker completed job ${this.jobId}: ${JSON.stringify(message)}`);
  }
}
