import { auth } from '../commons/components/Auth'
import { HcNavBar } from '../commons/components/HcNavBar'
import { audioDB, InterviewAudioItem } from '../commons/utils/AudioDB'
import { AudioBoComp } from './AudioBoComp'
import { AudioItemComp } from './AudioItemComp'
import { AudioRecordComp } from './AudioRecordComp'

@Component
export struct AudioView {
  @State list: InterviewAudioItem[] = []

  async aboutToAppear() {
    await audioDB.initStore()
    await this.getList()
  }

  async getList() {
    const user = auth.getUser()
    const list = await audioDB.query(user.id)
    this.list = list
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
            }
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
  }
}