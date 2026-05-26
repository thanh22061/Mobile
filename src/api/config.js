import { NativeModules, Platform } from 'react-native';

const getBaseUrl = () => {
  return 'http://172.20.10.2:5245/api';
};

export const BASE_URL = getBaseUrl();
console.log("API Base URL (config):", BASE_URL);
export const TIMEOUT_LIMIT = 10000; // 10 giây