import { it } from '@ohos/hypium'
import { auth } from '../../commons/components/Auth'
import { HcNavBar } from '../../commons/components/HcNavBar'
import { audioDB, InterviewAudioItem } from '../../commons/utils/AudioDB'
import { AudioBoComp } from './AudioBoComp'
import { AudioItemComp } from './AudioItemComp'
import { AudioRecordComp } from './AudioRecordComp'
import { InputDialog } from './InputDialog'
import { fileIo } from '@kit.CoreFileKit'
import { AudioPlayer } from './AudioPlayer'

@Component
export struct AudioView {
  @State list: InterviewAudioItem[] = []
  @State currentItem: InterviewAudioItem = {} as InterviewAudioItem
  @State isShow: boolean = false
  dialog = new CustomDialogController({
    builder: InputDialog({
      name: this.currentItem.name,
      onSubmit: async (name) => {
        const item = this.currentItem
        item.name = name
        await audioDB.update(item)
        await this.getList()
        this.dialog.close()
      }
    }),
    customStyle: true,
    alignment: DialogAlignment.Center
  })

  async aboutToAppear() {
    await audioDB.initStore()
    await this.getList()
  }

  async getList() {
    const user = auth.getUser()
    const list = await audioDB.query(user.id)
    this.list = list
  }

  @Builder
  ListItemSwiperBuilder(item: InterviewAudioItem) {
    Row() {
      Text('编辑')
        .actionButton($r('app.color.common_blue'))
        .onClick(() => {
          // 编辑名称对话框
          this.currentItem = item
          this.dialog.open()
        })
      Text('删除')
        .actionButton('#FF0033')
        .onClick(async () => {
          if (item.id) {
            await audioDB.delete(item.id)
            this.getList()
            // 删除录音文件
            await fileIo.unlinkSync(item.path)
          }
        })
    }
    .height('100%')
  }

  @Builder
  PlayerBuilder() {
    Column() {
      AudioPlayer({ item: this.currentItem })
    }
  }

  build() {
    Column() {
      HcNavBar({ title: '面试录音', showRightIcon: false })
      Column() {
        List() {
          ForEach(this.list, (item: InterviewAudioItem) => {
            ListItem() {
              AudioItemComp({
                item: item
              })
                .onClick(() => {
                  this.currentItem = item
                  this.isShow = true
                })
            }
            .swipeAction({
              end: this.ListItemSwiperBuilder(item)
            })
          })
        }
        .width('100%')
        .height('100%')
      }
      .width('100%')
      .layoutWeight(1)

      AudioRecordComp({
        onRecordEnd: async (item) => {
          // 入库
          await audioDB.insert(item)
          this.getList()
        }
      })
    }
    .width('100%')
    .height('100%')
    .bindContentCover($$this.isShow, this.PlayerBuilder())
  }
}

@Extend(Text)
function actionButton(color: ResourceColor) {
  .width(80)
  .aspectRatio(1)
  .backgroundColor(color)
  .textAlign(TextAlign.Center)
  .fontColor($r('app.color.white'))
}