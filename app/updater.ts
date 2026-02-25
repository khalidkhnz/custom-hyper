import type {BrowserWindow} from 'electron';

// Auto-updater disabled for Blackbox CLI (no update server)
// eslint-disable-next-line @typescript-eslint/no-unused-vars
const updater = (_win: BrowserWindow) => {
  console.log('Auto-updater disabled for Blackbox CLI');
};

export default updater;
