import axios, { AxiosError, AxiosRequestConfig, AxiosResponse, InternalAxiosRequestConfig } from '@ohos/axios'
import { QuestionType, User } from '../../models'
import { BusinessError } from '@kit.BasicServicesKit'
import { logger } from './Logger'
import { auth } from '../components/Auth'
import { promptAction, router } from '@kit.ArkUI'

/**
 * Http 请求工具，基于 axios 封装
 */
export const baseURL = 'https://api-harmony-teach.itheima.net/hm/'

export const instance = axios.create({
  baseURL,
  timeout: 100000
})

instance.interceptors.request.use((config: InternalAxiosRequestConfig) => {
  const user = auth.getUser()
  if (user.token) {
    config.headers.Authorization = `Bearer ${user.token}`
  }
  return config
}, (err: AxiosError) => {
  return Promise.reject(err)
})

instance.interceptors.response.use((res: AxiosResponse) => {
  if (res.data.code === 10000) {
    logger.debug('Req success', JSON.stringify(res.data.data))
    return res.data.data
  }
  logger.error('Req Error', JSON.stringify(res.data))
  return Promise.reject(res.data)
}, (error: AxiosError) => {
  logger.error('Req Error', JSON.stringify(error))
  if (error.response?.status === 401) {
    auth.setUser({} as User)
    router.pushUrl({
      url: 'pages/LoginPage'
    }, router.RouterMode.Single)
    promptAction.showToast({ message: '登录失效' })
  }
  return Promise.reject(error)
})


class HttpClient {
  // Get 请求可以省略第二个泛型，因为axios默认是any任何值可传
  request<ResponseData, RequestData = Object>(config: AxiosRequestConfig<RequestData>) {
    return instance<null, ResponseData, RequestData>(config)
  }
}

export const httpClient = new HttpClient()

// 痛点：泛型使用麻烦，使用响应结果麻烦, 所以使用axios请求
// interface Res {
//   message: string
//   code: number
//   data: QuestionType[]
// }
//
// instance<null, AxiosResponse<Res, null>, Object>({ url: 'question/type' }).then(res => {
//   // 需要的数据
//   logger.debug('ResData', JSON.stringify(res.data.data))
// }).catch((err: BusinessError) => {
//   logger.error('ResData', JSON.stringify(err))
// })