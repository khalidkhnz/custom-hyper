import type {BrowserWindow} from 'electron';

// Notifications disabled for Blackbox CLI
// eslint-disable-next-line @typescript-eslint/no-unused-vars
export default function fetchNotifications(_win: BrowserWindow) {
  // No-op: notification fetching disabled for Blackbox CLI
}
