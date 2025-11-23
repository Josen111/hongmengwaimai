import { promptAction } from "@kit.ArkUI";
import NavExample from "../view/NavExample";
import ListExample from "../view/ListExample";

@Entry
@Component
export default struct HomeFragment {
  @State message: string = 'Hello World';

  toast(s: string) {
    promptAction.showToast({
      message: s,
      duration: 1000,
      bottom: '360vp'
    })
  }

  @Builder
  componentBuilder() {
    Scroll() {
      Column() {
        Blank().height(50)
        // 轮播图
        Swiper() {
          Image($r('app.media.banner2'))
          Image($r('app.media.banner3'))
          Image($r('app.media.banner1'))
        }
        .margin({ left: 16, right: 16 })
        .borderRadius(10)
        .formSwiperStyle()
        .aspectRatio(2) // 设置和图片一致的宽高比
        .loop(true) // 开启循环
        .autoPlay(true) // 自动播放
        .interval(3000) // 自动播放间隔时间
        .vertical(false) // 横向
        // 定制小圆点
        .indicator(
          Indicator.dot()
            .itemWidth(6)
            .itemHeight(6)
            .color(Color.White)
            .selectedItemWidth(12)
            .selectedItemHeight(6)
            .selectedColor($r("app.color.btn_color"))
            .bottom(5)
        )

        NavExample()
          .borderRadius(10)
          .backgroundColor(Color.White)
          .margin({ left: 16, top: 16, right: 16 })

        // 列表
        ListExample()

      }
      .backgroundColor('#fcfaed')


    }
    .height('100%')
  }

  build() {
    Column() {
      this.componentBuilder()
    }
  }
}

@Styles
function formSwiperStyle() {
  .height(300)
  .width('100%')
}

