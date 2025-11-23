// 导入必要的模块和工具类
import { promptAction, router } from '@kit.ArkUI';
import Food from '../../modle/Food';
import MyData from '../../modle/MyData';
import DbUtil from '../../util/DbUtil';
import OrderBean from '../../modle/OrderBean';
import { preferences } from '@kit.ArkData';
import PreferenceUtil from '../../util/PreferencesUtil';
import { Path_Address } from '../AddressPage';

/**
 * 购物车页面组件
 * 实现了查看购物车商品、删除商品、计算总价以及下单/支付功能
 */
@Entry
@Preview
@Component
export default struct CartFragment {
  // 购物车商品总价状态
  @State sumPrice: number = 0
  // 接收父组件传递的购物车商品列表，变化时自动调用calculatePrice重新计算价格
  //当两者组合使用时，系统会在 cartList 属性发生变化时自动调用 calculatePrice 方法
  @Prop @Watch('calculatePrice') cartList: Food[] = [];
  @State eatType: string = '精选'

  /**
   * 计算购物车商品总价
   * 遍历cartList累加所有商品价格
   */
  calculatePrice() {
    let tempPrice = 0
    this.cartList.map((item: Food) => {
      tempPrice += item.price
    })
    this.sumPrice = tempPrice
  }

  /**
   * 删除单个商品
   * @param item1 要删除的商品对象
   */
  deleteOne(item1: Food) {
    // 从数据库中删除商品
    DbUtil.deleteFood(item1.id_)

    // 从本地列表中过滤掉被删除的商品
    const newArray = this.cartList.filter(item => item.id_ != item1.id_);
    this.cartList = newArray
    //this.calculatePrice()  // 注释掉的代码，因为@Watch会自动调用calculatePrice

    // 显示删除成功提示
    promptAction.showToast({
      message: '删除成功!',
      duration: 1000,
      bottom: '360vp'
    })
  }

  /**
   * 处理底部提交按钮点击事件（下单或支付）
   * @param isPay true表示支付，false表示下单
   */
  async commitBtn(isPay: boolean) {
    // 检查购物车是否为空
    if (this.sumPrice <= 0) {
      promptAction.showToast({
        message: '请选择商品!',
        duration: 1000,
        bottom: '360vp'
      })
      return
    }
    
    // 获取用户设置的收货地址
    let addressStr: preferences.ValueType = await PreferenceUtil.getPreferenceValue('addressStr', '')
    console.log('获取到的地址值:', addressStr)

    // 如果没有设置地址，则跳转到地址设置页面
    if (addressStr == '') {
      promptAction.showToast({
        message: '请先设置收货地址!',
        duration: 2000,
        bottom: '360vp'
      })
      router.pushUrl({
        url: Path_Address
      })
      return
    }
    
    // 处理数据库操作
    // 收集所有商品ID
    let selectArr: string[] = []
    this.cartList.map((item: Food) => {
      selectArr.push(item.id_)
    })
    
    // 批量删除购物车中的商品
    DbUtil.batchDeleteFood(selectArr)

    // 构造商品ID字符串（逗号分隔）
    let idsStr = ''
    selectArr.map((id: string, ind: number) => {
      if (ind != selectArr.length - 1) {
        idsStr = id + ','
      } else {
        idsStr = id
      }
    })

    // 创建订单对象并保存到数据库
    let order = new OrderBean()
    order.state = isPay ? 1 : 0         // 1表示已支付，0表示未支付
    order.total_price = this.sumPrice   // 订单总价
    order.score = this.sumPrice         // 积分等于总价
    order.goods_ids = idsStr            // 商品ID列表
    order.shop_name = ''                // 商店名称（此处为空）
    order.img_id = this.cartList[0].icon_id  // 使用第一个商品的图片作为订单图片
    DbUtil.insertOrder(order)

    // 清空本地购物车列表
    this.cartList = []

    // 显示操作成功提示
    promptAction.showToast({
      message: isPay ? '支付成功!' : '下单成功!',
      duration: 1000,
      bottom: '360vp'
    })
  }

  /**
   * 构建购物车主界面
   */
  build() {
    Flex({ direction: FlexDirection.Column }) {
      // 可滚动区域
      Scroll() {
        Column() {
          Blank().height(50)  // 顶部空白间距
          
          // 根据购物车是否为空显示不同内容
          if (this.cartList.length > 0) {
            // 购物车有商品时显示商品列表
            List({ space: '15vp' }) {
              ForEach(this.cartList, (item: Food, index?: number) => {
                ListItem() {
                  if (index !== undefined) {
                    this.CartItem(item, index)  // 显示单个商品项
                  }
                }
                .swipeAction({ end: this.DeleteBtn(item) })  // 添加侧滑删除功能
              })
            }
          } else {
            // 购物车为空时显示空状态视图
            Column() {
              this.emptyView();  // 空购物车提示
            }
            .width('100%')
            .height('50%')
          }
        }.height('100%')
      }
      .scrollBar(BarState.Off)  // 隐藏滚动条
      .margin({
        left: 12,
        right: 12,
        top: 16
      })
      .height('100%')

      // 底部操作栏（始终显示）
      this.BottomView()
    }
    .width('100%')
    .backgroundColor('#fcfaed')  // 背景色
  }

  /**
   * 构建底部操作栏
   * 包含总价显示、下单按钮和支付按钮
   */
  @Builder
  BottomView() {
    Flex({ justifyContent: FlexAlign.SpaceBetween }) {
      Flex({ alignItems: ItemAlign.Center, justifyContent: FlexAlign.End }) {
        // 总价标签
        Text('总计：')
          .fontSize(12)
          .fontWeight(FontWeight.Bold)
        
        // 价格显示（红色￥符号和金额）
        Text() {
          Span('￥')
            .fontSize(12)
            .fontColor('#e92f4f')
          Span(`${this.sumPrice}`)
            .fontSize(16)
            .fontColor('#e92f4f')
        }
        .margin({
          left: 8
        })

        // 下单按钮
        Button('下单', { type: ButtonType.Capsule, stateEffect: true })
          .backgroundColor((this.sumPrice == 0) ? '#ffe9792f' : '#e92f4f')  // 空购物车时灰色
          .fontSize(12)
          .margin({ left: 20 })
          .height(40)
          .width(100)
          .onClick(() => {
            this.commitBtn(false)  // 调用下单功能
          })
        
        // 支付按钮
        Button('支付', { type: ButtonType.Capsule, stateEffect: true })
          .backgroundColor((this.sumPrice == 0) ? '#ffe9792f' : '#e92f4f')  // 空购物车时灰色
          .fontSize(12)
          .margin({ left: 10 })
          .height(40)
          .width(100)
          .onClick(() => {
            this.commitBtn(true)  // 调用支付功能
          })
      }
      .height('100%')
    }
    .padding({
      right: 12,
      left: 12
    })
    .backgroundColor(Color.White)  // 白色背景
    .width('100%')
    .height(56)  // 固定高度
  }

  /**
   * 构建单个购物车商品项
   * @param item 商品对象
   * @param index 商品索引
   */
  @Builder
  CartItem(item: Food, index: number) {
    Flex({ direction: FlexDirection.Column, alignItems: ItemAlign.Center }) {
      // 商品分类标签行
      Row() {
        Text(this.eatType)
          .backgroundColor(Color.Red)
          .padding({
            left: 3,
            right: 3,
            top: 2,
            bottom: 2
          })
          .borderRadius(4)
          .fontSize(15)
          .fontColor(Color.White)

        Text($r('app.string.restaurant_name'))  // 餐厅名称
          .padding(2)
          .margin({ left: 5 })
          .fontSize(17)
          .fontColor(Color.Black)
      }
      .margin({ top: 12 })
      .width('100%')

      // 商品详情行
      Row() {
        // 商品图片
        Image(MyData.getFoodImg(item.icon_id))
          .height('80vp')
          .width('80vp')
          .objectFit(ImageFit.Cover)
          .margin({ left: 12 })
          .borderRadius(10)
        
        // 商品信息列
        Flex({ direction: FlexDirection.Column, justifyContent: FlexAlign.SpaceAround }) {
          Text(`${item.name}`)  // 商品名称
            .fontSize(14)
            .margin({ bottom: 8 })
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .maxLines(2)
            .width('100%')
          
          Text(`${item.des}`)   // 商品描述
            .fontSize('12')
            .maxLines(1)
            .fontColor('#99000000')
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .width('100%')
          
          // 商品价格行
          Flex({ justifyContent: FlexAlign.SpaceBetween }) {
            Text() {
              Span('￥')
                .fontSize(12)
                .fontColor('#e92f4f')
              Span(`${item.price}`)
                .fontSize(16)
                .fontColor('#e92f4f')
            }.width(100)
          }
          .width('100%')
        }
        .margin({
          left: 12,
          top: 12,
          bottom: 12
        })
        .width('40%')
      }
      .margin({ top: 5 })
      .width('100%')
    }
    .padding({
      left: 12,
      right: 12
    })
    .borderRadius(16)        // 圆角边框
    .backgroundColor(Color.White)  // 白色背景
    .width('100%')
    .height('135vp')
  }

  /**
   * 构建空购物车视图
   * 当购物车无商品时显示
   */
  @Builder
  emptyView() {
    Flex({
      justifyContent: FlexAlign.Center,
      alignItems: ItemAlign.Center,
      direction: FlexDirection.Column
    }) {
      // 显示空购物车图标
      Image($r('app.media.ic_empty'))
        .width(150)
        .height(150)
    }
    .width('100%')
    .height('100%')
  }

  /**
   * 构建侧滑删除按钮
   * @param item 要删除的商品对象
   */
  @Builder
  DeleteBtn(item: Food) {
    Flex({
      direction: FlexDirection.Column,
      justifyContent: FlexAlign.Center,
      alignItems: ItemAlign.End
    }) {
      Column() {
        // 删除图标
        Image($r('app.media.ic_trash'))
          .width(24)
          .height(24)
          .margin({ bottom: 10 })
        
        // 删除文字
        Text('删除')
          .fontSize(14)
          .fontColor(Color.White)
      }
      .padding({ right: 14 })
    }
    .onClick(() => {
      this.deleteOne(item)  // 点击时调用删除方法
    })
    .height(112)
    .width(80)
    .backgroundColor('#e92f4f')  // 红色背景
    .borderRadius(16)
    .margin({ left: -24 })
  }
}
