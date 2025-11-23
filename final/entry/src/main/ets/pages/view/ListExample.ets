import MyData from "../../modle/MyData"
import { RouteParam, ShopBean } from "../../modle/types"
import { router } from "@kit.ArkUI"
import { Path_List } from "../ListPage"

@Component
export default struct ListExample {
  @State message: string = '列表组件'

  build() {
    Column() {
      Text('商家推荐')
        .fontSize('16fp')
        .fontWeight(FontWeight.Medium)
        .alignSelf(ItemAlign.Start)
        .margin({left:10,top:20,bottom:10})
      // 列表
      List({ space: 12 }) {
        ForEach(MyData.shopBeanList, (item: ShopBean,index:number) => {
          ListItem() {
            Image(item.icon)
              .objectFit(ImageFit.Cover)// 图片填充模式
              .aspectRatio(2)//横纵比
              .borderRadius(6)
          }
          .margin({ left: '10vp', right: '10vp' })
          .onClick(() => {

            const p = new RouteParam()
            p.content = `${index + 1}`
            router.pushUrl({
              url: Path_List,
              params: p
            })
          })
        })
      }
      .width('95%')
      .lanes(2) // 排列个数
    }
  }


}