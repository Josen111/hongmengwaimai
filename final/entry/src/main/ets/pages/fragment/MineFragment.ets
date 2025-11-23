import router from '@ohos.router';
import { Path_Login } from '../../pages/LoginPage';
import MyData from '../../modle/MyData';
import { ItemType } from '../../modle/types';
import { promptAction } from '@kit.ArkUI';
import { Path_Address } from '../AddressPage';

@Preview
@Entry
@Component
export struct MineFragment {
  build() {
    Column() {
      Column() {
        // 用户描述组件
        MineUser()
        // 用户列表组件
        MineList()
        // 退出登录
        Button('退出登录')
          .width('90%')
          .height('40vp')
          .fontSize('16fp')
          .backgroundColor('#e5e8ea')
          .fontColor(Color.Red)
          .margin({
            top: '30vp'
          })
          .onClick(() => {
            router.replaceUrl({
              url: Path_Login
            }).catch((error: Error) => {
              // 异常处理
            })
          })
      }
      .width('100%')
      .height('100%')
      .margin('10vp')
      .padding('10vp')
    }
    .backgroundColor('#fcfaed')
  }
}

@Component
export struct MineUser {
  @State message: string = '用户描述';

  build() {
    Row() {
      Image($r('app.media.touxiang'))
        .width('50vp')
        .height('50vp')
        .borderRadius(7)
      Column() {
        Text('Josen')
          .fontSize('20fp')
        Text('Josen@qq.com')
          .fontSize('14fp')
          .margin({ top: '5vp' })
      }
      .alignItems(HorizontalAlign.Start)
      .margin({ left: '15vp' })
    }
    .alignItems(VerticalAlign.Center)
    .backgroundColor(Color.White)
    .width('100%')
    .height('100vp')
    .margin({
      top: '30vp',
      bottom: '12vp'
    })
    .borderRadius('25vp')
    .padding({
      left: '20vp'
    })
  }
}

@Component
export struct MineList {
  @State message: string = '用户列表';

  build() {
    List() {
      ForEach(MyData.mineList, (item: ItemType, index: number) => {
        ListItem() {
          Row() {
            Row({ space: 10 }) {
              Image(item.img)
                .width('22vp')
                .height('22vp')
              Text(item.title)
                .fontSize('16fp')
            }

            // 开关组件
            Toggle({
              type: ToggleType.Switch, isOn: false
            }).onChange((isChange: boolean) => {
              // isChange打开或关闭状态
              let tip: string = isChange ? '系统选项打开' : '系统选项关闭'
              promptAction.showToast({
                message: tip,
                duration: 2000
              })
            }).visibility(item.title == '推送开关' ? Visibility.Visible : Visibility.Hidden)
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)
          .padding('12vp')
          .onClick(() => {
            this.itemClick(index)
          })
        }
        .height('50vp')
      })
    }
    .width('100%')
    .backgroundColor(Color.White)
    .borderRadius('25vp')
    .divider({
      color: '#dddddd',
      strokeWidth: '1vp',
      startMargin: '46vp', // 分割线开始位置
      endMargin: '12vp' // 分割线结束位置
    })
    .padding({
      top: '5vp',
      bottom: '5vp'
    })
  }

  itemClick(index: number) {
    switch (index) {
      case 0:
        router.pushUrl({
          url: Path_Address
        })
        break
      case 1:
        promptAction.showDialog({
          title: '会员提醒', //弹窗标题
          message: $r('app.string.huiyuan_date'), //弹窗内容
          buttons: [// 按钮的数组
            {
              text: '确认',
              color: '#4bb0c4'
            },
            {
              text: '取消',
              color: '#ffbab6b6'
            },
          ],
        })
          .then(data => {
            console.info('click button: index=0');
          })
          .catch((err: Error) => {
            console.info('showDialog error: index=0');
          })
        break;
      case 2:
        promptAction.showToast({
          message: '已经是最新版本,无需升级',
          duration: 2000,
          bottom: '360vp'
        })
        break;
      case 3:
        promptAction.showDialog({
          title: '隐私政策', //弹窗标题
          message: $r('app.string.privacy_content'), //弹窗内容
          buttons: [// 按钮的数组
            {
              text: '确认',
              color: '#4bb0c4'
            },
            {
              text: '取消',
              color: '#ffbab6b6'
            },
          ],
        })
          .then(data => {
            console.info('click button: privacy_content');

          })
          .catch((err: Error) => {
            console.info('showDialog error: privacy_content');
          })
        break;
      case 4:
        promptAction.showDialog({
          title: '关于我们', //弹窗标题
          message: $r('app.string.about_content'), //弹窗内容
          buttons: [// 按钮的数组
            {
              text: '确认',
              color: '#4bb0c4'
            },
            {
              text: '取消',
              color: '#ffbab6b6'
            },
          ],
        })
          .then(data => {
            console.info('click button: privacy_content');

          })
          .catch((err: Error) => {
            console.info('showDialog error: privacy_content');
          })
        break;
      default:
        break;
    }
  }
}