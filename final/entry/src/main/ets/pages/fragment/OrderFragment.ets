import { promptAction, router } from '@kit.ArkUI';
import MyData from '../../modle/MyData';
import OrderBean from '../../modle/OrderBean';
import DbUtil from '../../util/DbUtil';
import Toast from '../../util/Toast';

export const Path_Order = 'pages/OrderPage'

@Entry
@Preview
@Component
export default struct OrderPage {
  @Prop orderList: OrderBean[] = [];

  build() {
    Flex({ direction: FlexDirection.Column }) {
      Blank().height(50).width('100%')

      Scroll() {
        Column() {
          if (this.orderList.length > 0) {
            List({ space: '15vp' }) {
              ForEach(this.orderList, (item: OrderBean, index?: number) => {
                ListItem() {
                  if (index !== undefined) {
                    this.OrderItem(item, index)
                  }
                }
                .swipeAction({ end: this.DeleteBtn(item) })
              })
            }
          } else {
            Column() {
              //没有数据
              this.emptyView();
            }
            .width('100%')
            .height('50%')
          }
        }.height('100%')
      }
      .scrollBar(BarState.Off)
      .margin({
        left: 12,
        right: 12,
        top: 16
      })
      .height('100%')
    }
    .width('100%')
    .backgroundColor('#fcfaed')
  }

  @Builder
  OrderItem(item: OrderBean, index: number) {
    Flex({ direction: FlexDirection.Column, alignItems: ItemAlign.Center }) {

      Row() {
        Row() {
          Text((item.state == 1) ? '已支付' : '未支付')
            .textAlign(TextAlign.Center)
            .fontSize(14)
            .fontColor(Color.White)
        }
        .height(24)
        .padding({ left: 4, right: 4 })
        .alignItems(VerticalAlign.Center)
        .justifyContent(FlexAlign.Center)
        .backgroundColor(Color.Red)
        .borderRadius(4)

        Text(`订单编号：${item.order_code}`)
          .margin({ left: 5 })
          .fontSize(15)
          .fontColor('#ff807e7e')
      }
      .alignItems(VerticalAlign.Center)
      .height('auto')
      .margin({ top: 12 })
      .width('100%')

      Row() {
        Image(MyData.getFoodImg(item.img_id))
          .height('80vp')
          .width('80vp')
          .objectFit(ImageFit.Cover)
          .borderRadius(10)
        Column() {
          Text(`总价：￥${item.total_price}`)
            .fontSize(16)
            .maxLines(1)
            .fontColor('#99000000')
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .width('100%')

          Text(`创建日期：${item.date_added}`)
            .fontSize(12)
            .maxLines(1)
            .fontColor('#ffec8093')
            .width('100%')
            .margin({ top: 5 })

          if (item.state == 0) {
            RelativeContainer() {
              Button('立即支付', { type: ButtonType.Capsule, stateEffect: true })
                .backgroundColor('#ffe9792f')
                .fontSize(12)
                .margin({ left: 20 })
                .height(30)
                .width(100)
                .onClick(() => {
                  item.state = 1
                  this.commitBtn(item)
                })
                .alignRules({
                  right: {
                    anchor: '__container__',
                    align: HorizontalAlign.End
                  }
                })
            }
            .width('100%')
            .margin({ top: 5 })
          }

        }
        .margin({
          left: 12, top: 18
        })
        .height('100%')
        .layoutWeight(1)
      }
      .margin({ top: 5 })
      .width('100%')
    }
    .padding({
      left: 12,
      right: 12
    })
    .borderRadius(16)
    .backgroundColor(Color.White)
    .width('100%')
    .height('135vp')
    .onClick(() => {
      Toast.show(`订单编号: ${item.order_code}`)
    })
  }

  @Builder
  emptyView() {
    Flex({
      justifyContent: FlexAlign.Center,
      alignItems: ItemAlign.Center,
      direction: FlexDirection.Column
    }) {
      Image($r('app.media.ic_empty'))
        .width(150)
        .height(150)
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  DeleteBtn(item: OrderBean) {
    Flex({
      direction: FlexDirection.Column,
      justifyContent: FlexAlign.Center,
      alignItems: ItemAlign.End
    }) {
      Column() {
        Image($r('app.media.ic_trash'))
          .width(24)
          .height(24)
          .margin({ bottom: 10 })
        Text('删除')
          .fontSize(14)
          .fontColor(Color.White)
      }
      .padding({ right: 14 })
    }
    .onClick(() => {
      this.deleteOne(item)
    })
    .height(112)
    .width(80)
    .backgroundColor('#e92f4f')
    .borderRadius(16)
    .margin({ left: -24 })
  }

  /**
   * 删除单个触发
   */
  deleteOne(item1: OrderBean) {
    DbUtil.deleteOrder(item1.id!)

    const newArray = this.orderList.filter(item => item.id != item1.id);
    this.orderList = newArray
    //this.calculatePrice()

    promptAction.showToast({
      message: '删除成功!',
      duration: 1000,
      bottom: '360vp'
    })
  }

  /**
   * 点击底部提交按钮
   */
  commitBtn(item: OrderBean) {

    DbUtil.updateOrder(item)

    try {
      //处理本地数据
      let tempArr: OrderBean[] = [];
      this.orderList.map((v, index) => {
        if (v.id == item.id) {
          v.state = 1
        }
        tempArr.push(v)
      })

      this.orderList = tempArr
      console.log('this.orderList.length=' + this.orderList.length)
    } catch (e) {

    }
    promptAction.showToast({
      message: '支付成功!',
      duration: 1000,
      bottom: '360vp'
    })
  }
}