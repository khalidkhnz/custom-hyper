import type {BrowserWindow} from 'electron';

// Notifications disabled for Blackbox CLI
export default function fetchNotifications(_win: BrowserWindow) {
  // No-op: notification fetching disabled for Blackbox CLI
}
