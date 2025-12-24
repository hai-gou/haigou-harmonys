import axios, { AxiosInstance, AxiosResponse, InternalAxiosRequestConfig } from '@ohos/axios'
import { API_BASE_URL, API_TIMEOUT } from '../config/config'

const instance: AxiosInstance = axios.create({
  baseURL: API_BASE_URL,
  timeout: API_TIMEOUT
});

instance.interceptors.request.use((config: InternalAxiosRequestConfig) => {
  return config;
}, (err: Error) => {
  return Promise.reject(err);
})

instance.interceptors.response.use((response: AxiosResponse) => {
  return response;
}, (err: Error) => {
  console.error("API Error", JSON.stringify(err))
  return Promise.reject(err);
})

export default instance
