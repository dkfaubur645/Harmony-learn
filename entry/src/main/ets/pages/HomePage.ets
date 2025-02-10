import { auth, UserStoreKey } from '../commons/components/Auth'
import { HcClockIn } from '../commons/components/HcClockIn'
import { HcSearchBox } from '../commons/components/HcSearchBox'
import { HcTag } from '../commons/components/HcTag'
import { HomeCategory } from '../views/home/HomeCategory'
import { scanBarcode } from '@kit.ScanKit'
import { httpClient } from '../commons/utils/HttpClient'
import { QuestionDetail, User } from '../models'
import { promptAction, router } from '@kit.ArkUI'
import { tracking } from '../commons/utils/Tracking'
import { requestClockIn } from '../commons/utils'

@Component
export struct HomePage {
  @StorageProp('topHeight')
  topHeight: number = 0
  @StorageProp(UserStoreKey)
  user: User = {} as User

  aboutToAppear(): void {
    tracking.report(true)
  }

  @Builder
  SwiperItemBuilder(src: ResourceStr) {
    Row() {
      Image(src)
        .width('100%')
        .aspectRatio(2.65)
        .objectFit(ImageFit.Fill)
    }
    .width('100%')
    .padding({ left: 16, right: 16 })
  }

  async scanQuestionCode() {
    // 1.唤起扫码界面
    try {
      //     正常唤起扫码
      //   唤起扫码界面
      const res = await scanBarcode.startScanForResult(getContext())
      promptAction.showToast({
        message: JSON.stringify(res)
      })
      const item = await httpClient.request<QuestionDetail>({
        url: 'hm/question/' + res.originalValue
      })
      if (!item) {
        return promptAction.showToast({
          message: '请你扫我分享的码~'
        })
      }
      router.pushUrl({
        url: 'pages/QuestionPage',
        params: {
          item,
          list: [item]
        }
      })
    } catch (e) {
      promptAction.showToast({
        message: '当前设备不支持扫码'
      })
    }
  }

  build() {
    Column() {
      Row({ space: 10 }) {
        Image($r('app.media.ic_home_scan'))
          .width(24)
          .aspectRatio(1)
          .onClick(() => {
            auth.checkAuth(() => {
              this.scanQuestionCode()
            })
          })
        // 搜索框
        HcSearchBox({ layoutWeightValue: 1 })
        HcClockIn({ clockInCount: this.user.clockinNumbers })
          .onClick(() => {
            requestClockIn()
          })
      }
      .padding({ left: 16, right: 16 })
      .width('100%')
      .height(64)

      Swiper() {
        ForEach([$r('app.media.banner_ai'), $r('app.media.banner_pj'), $r('app.media.banner_qa')],
          (item: ResourceStr) => {
            this.SwiperItemBuilder(item)
          })
      }
      .margin({ top: 16, bottom: 16 })
      .autoPlay(true)
      .indicator(DotIndicator.dot()
        .bottom(4)
        .itemHeight(4)
        .selectedItemHeight(4)
        .selectedColor($r('app.color.white')))

      Column() {
        HomeCategory()
      }
      .width('100%')
      .layoutWeight(1)
      .backgroundColor($r('app.color.white'))

    }
    .padding({ top: this.topHeight })
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.common_gray_bg'))
  }
}