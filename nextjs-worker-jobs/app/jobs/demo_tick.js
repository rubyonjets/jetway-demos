export default class DemoTickJob {
  perform(scheduledAt) {
    console.log(`Scheduled demo_tick at ${scheduledAt}`);
  }
}
