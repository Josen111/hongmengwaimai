import { router } from '@kit.ArkUI';
import MyData from '../modle/MyData';
import { GoodsType, RouteParam } from '../modle/types';
import PreferenceUtil from '../util/PreferencesUtil';
import Toast from '../util/Toast';

export const Path_Detail = 'pages/DetailPage';

@Entry
@Component
struct DetailPage {
  @State goods: GoodsType = new GoodsType(); // 商品信息
  @State isFavorite: boolean = false; // 是否收藏

  aboutToAppear(): void {
    // 获取路由参数
    const routeParam = router.getParams() as RouteParam;
    if (routeParam && routeParam.content) {
      const foodId = routeParam.content as string;
      // 根据ID获取食物信息
      this.goods = this.getGoodsByFoodId(foodId);
      // 加载收藏状态
      this.loadFavoriteStatus();
    }
  }

  // 根据食物ID获取商品信息
  getGoodsByFoodId(foodId: string): GoodsType {
    // 遍历所有分类查找对应的食物
    for (let category of MyData.categoryList) {
      for (let food of category.foodList) {
        if (food.id_ === foodId) {
          // 创建并返回对应的 GoodsType 对象
          const goods = new GoodsType();
          goods.id = parseInt(foodId);
          goods.img_id = food.icon_id;
          goods.title = food.name;
          goods.desc = food.des;
          goods.goods_desc = `${food.name}是一道美味的佳肴，选用新鲜食材精心制作而成，口感丰富，营养均衡。`;
          goods.comment = food.stock;
          goods.rate = 4.5; // 默认评分
          goods.real_price = food.price;
          goods.sub_price = food.price + 5; // 原价比现价高5元
          return goods;
        }
      }
    }
    return new GoodsType(); // 返回默认商品
  }

  // 加载收藏状态
  async loadFavoriteStatus(): Promise<void> {
    try {
      const key = 'favorite_goods_' + this.goods.id;
      const value = await PreferenceUtil.getPreferenceValue(key, false);
      this.isFavorite = value as boolean;
    } catch (error) {
      console.error('检查收藏状态异常:', error);
    }
  }

  // 切换收藏状态
  async toggleFavorite(): Promise<void> {
    this.isFavorite = !this.isFavorite;
    try {
      const key = 'favorite_goods_' + this.goods.id;
      await PreferenceUtil.putPreferenceValue(key, this.isFavorite);
      const msg = this.isFavorite ? '收藏成功' : '已取消收藏';
      Toast.show(msg);
    } catch (error) {
      console.error('切换收藏状态异常:', error);
      Toast.show('操作异常');
    }
  }

  build() {
    Column() {
      // 顶部导航栏
      Row() {
        // 返回按钮
        Image($r('app.media.back'))
          .width(30)
          .height(30)
          .margin({ left: 16 })
          .onClick(() => {
            router.back();
          })

        Blank()

        // 标题
        Text('菜品详情')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)

      }
      .height(50)
      .backgroundColor('#f5f5f5')
      .alignItems(VerticalAlign.Center)

      Scroll() {
        Column() {
          // 商品图片
          Image(MyData.getFoodImg(this.goods.img_id))
            .width('100%')
            .height(300)
            .objectFit(ImageFit.Cover)
            .margin({ top:-100,bottom: 30 })

          // 商品信息
          Column() {
            // 商品标题和收藏按钮行
            Row() {
              Text(this.goods.title)
                .fontSize(24)
                .fontWeight(FontWeight.Bold)
                .layoutWeight(1)

              // 收藏按钮放在标题行右侧
              Image(this.isFavorite ? $r('app.media.favorite_filled') : $r('app.media.favorite_outline'))
                .width(30)
                .height(30)
                .margin({ right: 16 })
                .fillColor(this.isFavorite ? Color.Red : Color.Gray)
                .onClick(() => {
                  this.toggleFavorite();
                })
            }
            .width('100%')
            .margin({ bottom: 10 })

            // 商品评分
            Row() {
              Text(`评分: ${this.goods.rate}`)
                .fontSize(16)
                .fontColor('#666')

              Blank()

              Text(`${this.goods.comment}条评论`)
                .fontSize(14)
                .fontColor('#999')
            }
            .width('100%')
            .margin({ bottom: 20 })

            // 价格信息
            Row() {
              Text(`¥${this.goods.real_price}`)
                .fontSize(28)
                .fontColor(Color.Red)
                .fontWeight(FontWeight.Bold)

              if (this.goods.sub_price > 0) {
                Text(`¥${this.goods.sub_price}`)
                  .fontSize(16)
                  .fontColor('#999')
                  .decoration({ type: TextDecorationType.LineThrough })
                  .margin({ left: 10 })
              }

              Blank()
            }
            .width('100%')
            .margin({ bottom: 20 })

            // 商品描述
            Text('商品详情')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .width('100%')
              .textAlign(TextAlign.Start)
              .margin({ bottom: 10 })

            Text(this.goods.goods_desc)
              .fontSize(14)
              .fontColor('#333')
              .width('100%')
              .textAlign(TextAlign.Start)
          }
          .padding({ left: 16, right: 16 })
        }
      }
      .layoutWeight(1)

      // 底部操作栏
      Row() {
        // 加入购物车按钮
        Button('加入购物车')
          .backgroundColor(Color.Orange)
          .fontColor(Color.White)
          .layoutWeight(1)
          .margin({ left: 16, right: 8 })
          .onClick(() => {
            Toast.show('已加入购物车');
          })

        // 立即购买按钮
        Button('立即购买')
          .backgroundColor(Color.Red)
          .fontColor(Color.White)
          .layoutWeight(1)
          .margin({ left: 8, right: 16 })
          .onClick(() => {
            Toast.show('立即购买');
          })
      }
      .height(50)
      .backgroundColor(Color.White)
      .alignItems(VerticalAlign.Center)
    }
    .height('100%')
    .backgroundColor('#f5f5f5')
  }

}
