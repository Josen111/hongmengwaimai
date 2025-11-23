import MyData from "../../modle/MyData"
import { ItemType, RouteParam } from "../../modle/types"
import { router } from "@kit.ArkUI"
import { Path_List } from "../ListPage"

@Component
export default struct NavExample {
  @State message: string = '导航组件'

  build() {
    Column() {
      Grid() {
        ForEach(MyData.funcAreaList, (item: ItemType, index: number) => {
          GridItem() {
            Column() {
              Image(item.img)
                .width('25vp')
                .height('25vp')
              Text(item.title)
                .fontSize('14fp')
                .margin({ top: '4vp' })
            }
            .onClick(() => {
              const p = new RouteParam()
              p.content = `${index + 1}`
              router.pushUrl({
                url: Path_List,
                params: p
              })
            })
          }
        })
      }
      .columnsTemplate('1fr 1fr 1fr 1fr')   //创建4列等宽的网格，每列占1份弹性空间
      .rowsTemplate('1fr 1fr')  //创建2行等高的网格，每行占1份弹性空间
      .height('120vp')
      .rowsGap('12vp') //行间距
      .columnsGap('8vp') //列间距
      .width('95%')
      .margin('13vp')
      .padding({
        top: '10vp',
        bottom: '10vp'
      })
    }

  }
}