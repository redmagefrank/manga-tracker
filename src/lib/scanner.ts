// Whether this install can scan barcodes.

import { requireOptionalNativeModule } from 'expo';
import { Platform } from 'react-native';

/**
 * False on the web, and on phones whose installed app predates the camera (it comes with a new
 * install, while updates over the air reach both). Nothing may import expo-camera before this
 * says true: on an older install the import itself fails.
 */
export const canScan = () => Platform.OS !== 'web' && Boolean(requireOptionalNativeModule('ExpoCamera'));
