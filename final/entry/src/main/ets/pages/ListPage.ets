import Food from "../modle/Food";
import { Category } from "../modle/Food";
import MyData from "../modle/MyData";
import Toast from "../util/Toast";
import { router } from "@kit.ArkUI";
import { RouteParam, ShopBean } from "../modle/types";
import PreferenceUtil from "../util/PreferencesUtil";
import { Path_Detail } from './DetailPage'
import DbUtil from "../util/DbUtil";

export const Path_List = 'pages/ListPage'

@Entry
@Component
export struct ShopPage {
  @State currCateIndex: number = 0;   //当前选中的分类索引
  @State currFoodIndex: number = 0;   //当前选中的商品索引
  @State shopBean: ShopBean = MyData.shopBeanList[0]   //商家信息
  @State cateList: Category[] = []   //分类列表
  @State rightFoodList: Food[] = []  //右侧食物列表
  @State isFavorite: boolean = false; // 是否收藏当前店铺
  allFood: Food[] = []               //所有食物
  searchkeyStr: string = ''          // 搜索关键字字符串

  //页面即将显示时的初始化方法
  aboutToAppear(): void {
    console.log(JSON.stringify(router.getParams()))
    //获取页面跳转时传递的路由参数
    const routeParam = router.getParams() as RouteParam
    //从路由参数中提取店铺ID
    let shop_id = routeParam.content as string
    //根据店铺ID获取并设置当前店铺信息
    this.shopBean = MyData.getShopById(shop_id)
    //初始化分类列表数据
    this.cateList = MyData.categoryList
    //设置默认显示的右侧食物列表为第一个分类下的食物
    this.rightFoodList = this.cateList[this.currCateIndex].foodList
    // 遍历所有分类及其食物列表，将所有食物收集到allFood数组中，用于后续的搜索功能
    this.cateList.map((cate, cateInd) => {
      cate.foodList.map((food) => {
        this.allFood.push(food)
      })
    })

    // 检查当前店铺是否已被收藏
    this.loadFavoriteStatus();
  }

  // 加载收藏状态
  async loadFavoriteStatus(): Promise<void> {
    try {
      console.log('开始加载收藏状态，店铺ID:', this.shopBean.id);
      const key = 'favorite_' + this.shopBean.id;
      const value = await PreferenceUtil.getPreferenceValue(key, false);
      this.isFavorite = value as boolean;
      console.log('加载收藏状态完成，key:', key, 'value:', value);
    } catch (error) {
      console.error('检查收藏状态异常:', error);
    }
  }

  // 切换收藏状态
  async toggleFavorite(): Promise<void> {
    this.isFavorite = !this.isFavorite;
    console.log('切换收藏状态，新状态:', this.isFavorite, '店铺ID:', this.shopBean.id);

    try {
      const key = 'favorite_' + this.shopBean.id;
      await PreferenceUtil.putPreferenceValue(key, this.isFavorite);
      const msg = this.isFavorite ? '收藏成功' : '已取消收藏';
      Toast.show(msg);
      console.log('保存收藏状态完成，key:', key, 'value:', this.isFavorite);
    } catch (error) {
      console.error('切换收藏状态异常:', error);
      Toast.show('操作异常');
    }
  }

  //搜索按钮点击事件处理函数
  onSearchClick() {
    this.rightFoodList = []
    //遍历所有食物数组进行搜索匹配
    this.allFood.map((food) => {
      if (food.name.indexOf(this.searchkeyStr) >= 0) {
        this.rightFoodList.push(food)
      }
    })
  }

  //分类点击事件处理函数
  onCateClick(cateIndex: number) {
    this.currCateIndex = cateIndex
    this.rightFoodList = this.cateList[this.currCateIndex].foodList
  }

  onAddBtnClick(item: Food) {
    Toast.show('加入成功')
    DbUtil.insertFood(item)
  }

  build() {
    Column() {
      Stack() {
        Image(this.shopBean?.backgroud_img).height('100%').width('100%')
        Column() {
          Blank().height(30)

          //相对布局容器
          RelativeContainer() {
            Image($r('app.media.back'))
              .width(30)
              .height(30)
              .margin({ left: 16 })
              .alignRules({
                left: {          // 水平方向：左对齐
                  anchor: '__container__',       // 相对于父容器
                  align: HorizontalAlign.Start   // 左边缘对齐
                },
                center: {       // 垂直方向：居中对齐
                  anchor: '__container__',
                  align: VerticalAlign.Center    // 垂直居中
                }
              })
          }
          .width('100%')
          .height(40)
          //.backgroundColor($r('app.color.main'))
          .onClick(() => {
            router.back()
          })

          Blank().layoutWeight(1)

          Column() {
            Row() {
              Text(this.shopBean?.name)
                .fontWeight(400)
                .fontSize(20)
                .fontWeight(FontWeight.Bold)
                .fontColor(Color.White)
                .margin({ right: 10 })

              // 收藏按钮
              Image(this.isFavorite ? $r('app.media.favorite_filled') : $r('app.media.favorite_outline'))
                .width(25)
                .height(25)
                .fillColor(this.isFavorite ? Color.Red : Color.White)
                .onClick(() => {
                  this.toggleFavorite();
                })

              Text(`[餐厅星级:${this.shopBean?.rate}]`)
                .fontColor(Color.White)
                .fontSize(15)
            }
            .margin({ left: 18 })

            Row() {
              Image($r('app.media.map'))
                .width(15)
                .margin({ right: 5 })
                .fillColor(Color.Red)
              Text(this.shopBean?.address)
                .fontColor(Color.White)
                .fontSize(15)
            }.margin({ top: 6 })

            Text(`最近好评数：${this.shopBean?.comment}`)
              .fontColor(Color.White)
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor(Color.White)
              .margin({ top: 6, left: 18 })
          }
          .padding({ left: 16, bottom: 10 })
          .width('100%')
          .alignItems(HorizontalAlign.Start)
        }
        .height('100%')
      }.height(200)

      // 搜索框
      Row() {
        Image($r('app.media.search'))
          .width(21)
          .margin({ left: 16 })

        TextInput({ placeholder: '搜索食物' })
          .textAlign(TextAlign.Start)
          .backgroundColor(Color.Transparent)
          .onChange((value: string, previewText?: PreviewText) => {
            this.searchkeyStr = value
          })
          .layoutWeight(1)

        Text('搜索')
          .fontSize(16)
          .fontColor(Color.White)
          .backgroundColor($r("app.color.btn_color"))
          .margin({ right: 16 })
          .padding({
            left: 14,
            top: 4,
            right: 14,
            bottom: 4
          })
          .borderRadius(13)
          .onClick(() => {
            this.onSearchClick()
          })
      }
      .margin(16)
      .borderRadius(20)
      .backgroundColor($r('app.color.tint_gray'))

      // 商品列表
      Row() {
        // 左侧分类
        Column() {
          Scroll() {
            List() {
              ForEach(this.cateList, (cate: Category, cateIndex: number) => {
                ListItem() {
                  Column() {
                    Image(MyData.getCateIcon(cate.logo_id))
                      .width(20)
                      .height(20)
                      .borderRadius(5)
                    Text(cate.name)// 根据实际情况显示数据项的某个属性
                      .fontSize(14)
                      .margin({ top: 5 })
                      .width('100%')
                      .textAlign(TextAlign.Center) // 设置文字横向居中
                  }
                  .height(60)
                  .padding({ top: 6, bottom: 6 })
                  .alignItems(HorizontalAlign.Center)
                  .justifyContent(FlexAlign.Center)
                  .border({             //左侧边框宽度 5，颜色根据是否选中动态变化
                    width: { left: 5 },
                    color: this.currCateIndex === cateIndex ?
                    $r('app.color.tint_main') : Color.White,
                  })
                  .backgroundColor(this.currCateIndex === cateIndex ?
                  Color.White : $r('app.color.gray_bg'))      //背景色根据选中状态切换
                  .onClick(() => {

                    this.onCateClick(cateIndex)
                  })
                }

              });
            }
          }
          .scrollable(ScrollDirection.Vertical)
          .scrollBarWidth(5)
          .edgeEffect(EdgeEffect.Fade)   //边缘效果为淡出效果
          .scrollBar(BarState.Off)     //关闭滚动条显示
        }
        .width('25%')
        .height('100%')
        .backgroundColor($r('app.color.gray_bg'))
        .alignItems(HorizontalAlign.Start)
        .justifyContent(FlexAlign.Start)
        .margin({ left: 0 })

        // 右侧菜品
        Column() {
          List() {
            ForEach(this.rightFoodList, (item: Food, index: number) => {
              ListItem() {
                Row() {
                  Column() {
                    Image(MyData.getFoodImg(item.icon_id))
                      .width(90)
                      .height(90)
                      .borderRadius(10)
                  }

                  Column() {
                    Text(item.name)
                    Text('评分：' + item.stock)
                      .fontSize(12)
                      .fontColor('#ffcac9c9')
                      .margin({ top: 5 })
                    Text("￥ " + item.price)
                      .margin({ top: 5 })
                      .fontColor(Color.Red)
                    Row() {
                      Button({ type: ButtonType.Normal, stateEffect: true }) {
                        Row() {
                          Text('加入菜单').fontSize(12).fontColor(0xffffff).margin({ left: 5, right: 5 })
                        }.alignItems(VerticalAlign.Center)
                      }
                      .borderRadius(15)
                      .padding({
                        left: 8,
                        right: 8,
                        top: 5,
                        bottom: 5
                      })
                      .margin({ top: 5 })
                      .backgroundColor($r("app.color.btn_color"))
                      .onClick(() => {
                        this.onAddBtnClick(item)
                      })
                    }
                    .width('100%')
                    .padding({ right: 30 })
                    .justifyContent(FlexAlign.End)
                  }
                  .alignItems(HorizontalAlign.Start)
                  .margin({ left: 10, top: 0 })
                  .layoutWeight(1)
                }
                .width('100%')
                .height(90)
                .margin({ left: 10, top: 10 })
                .onClick(() => {
                  // 跳转到详情页，传递菜品ID
                  const param = new RouteParam()
                  param.content = item.id_
                  router.pushUrl({
                    url: Path_Detail,
                    params: param
                  })
                })
              }
            })
          }
        }
        .width('75%')
        .height('100%')
        .backgroundColor(Color.White)


      }

    }
    .height('100%')
    .width('100%')
    .justifyContent(FlexAlign.Start)

  }
}