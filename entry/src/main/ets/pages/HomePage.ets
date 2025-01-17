import { HcSearchBox } from '../commons/components/HcSearchBox'

@Component
export struct HomePage {
  @StorageProp('topHeight')
  topHeight: number = 0

  build() {
    Column() {
      Row() {
        Image($r('app.media.ic_home_scan'))
          .width(24)
          .aspectRatio(1)
        // 搜索框
        HcSearchBox({ layoutWeightValue: 1 })
      }
      .padding({ left: 16, right: 16 })
      .width('100%')
      .height(64)
    }
    .padding({ top: this.topHeight })
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.common_gray_bg'))
  }
}