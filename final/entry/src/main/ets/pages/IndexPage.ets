import Food from '../modle/Food';
import OrderBean from '../modle/OrderBean';
import DbUtil from '../util/DbUtil';
import CartFragment from './fragment/CartFragment';
import HomeFragment  from './fragment/HomeFragment';
import { MineFragment } from './fragment/MineFragment';
import OrderFragment from './fragment/OrderFragment';
export const Path_Index = 'pages/IndexPage'

@Entry
@Component
struct MainPage {
  @State message: string = 'Hello World';
  @State selectedIndex: number = 0 //记录当前选中的Tab索引
  @State cartList: Food[] = [];      //存储购物车食品列表
  @State orderList: OrderBean[] = []; //存储订单列表
  //自定义Tab构建器  根据当前选中状态显示不同图标和文字颜色
  @Builder
  myBuilder(itemIndex: number, title: string, icon1: ResourceStr, icon2: ResourceStr) {
    Column() {
      Image(itemIndex == this.selectedIndex ? icon2 : icon1)
        .width(24)
        .height(24)
        .objectFit(ImageFit.Contain)
      Text(title)
        .fontColor(itemIndex == this.selectedIndex ? Color.Red : Color.Black)
        .fontSize(12)
        .margin({ top: 4 })
        .maxLines(1)  // 限制为单行显示
        .textOverflow({ overflow: TextOverflow.Ellipsis })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Center)
  }

  build() {
    Column() {
      Tabs({
        barPosition: BarPosition.End
      }) {
        TabContent() {
          HomeFragment()
        }
        .tabBar(this.myBuilder(0, '首页', $r('app.media.home_black'), $r('app.media.home_red')));

        TabContent() {
          CartFragment({ cartList: this.cartList })
        }
        .tabBar(this.myBuilder(1, '购物车', $r('app.media.diancan_black'), $r("app.media.diancan_red")))

        TabContent() {
          OrderFragment({ orderList: this.orderList })
        }
        .tabBar(this.myBuilder(2, '订单', $r('app.media.shop'), $r('app.media.shop_active')))

        TabContent() {
          MineFragment()
        }
        .tabBar(this.myBuilder(3, '我的', $r('app.media.mine_black'), $r('app.media.mine_red')))

      }
      .layoutWeight(1)
      .padding({ bottom: 20 })
      .onChange(async (index) => {
        if (index == 1) {
          this.cartList = await DbUtil.queryFoodList()  //切换到购物车Tab(index=1)时，从数据库查询食物列表更新 cartList
        } else if (index == 2) {
          this.orderList = await DbUtil.queryOrderList() //切换到订单Tab(index=2)时，从数据库查询订单列表更新 orderList
        }
        this.selectedIndex = index
      })
    }
    .height('100%')
    .width('100%')
  }
}