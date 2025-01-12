import { fullScreen } from '../commons/utils/fullScreen'
import { statusBar } from '../commons/utils/StatusBar'

@Entry
@Component
struct Index {
  @StorageProp('topHeight') topHeight: number = 0
  @StorageProp('bottomHeight') bottomHeight: number = 0

  build() {
    Column() {
      Text('top')
      Blank()
      Text('bottom')
      Button('开启沉浸式')
        .onClick(() => {
          fullScreen.enable()
        })
      Button('关闭沉浸式')
        .onClick(() => {
          fullScreen.disable()
        })
      Button('light')
        .onClick(() => {
          statusBar.setLightBar()
        })
      Button('Dark')
        .onClick(() => {
          statusBar.setDarkBar()
        })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('red')
    .padding({ top: this.topHeight, bottom: this.bottomHeight })
  }
}