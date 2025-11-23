// 导入页面路由模块
import router from '@ohos.router';
// 导入弹窗
import promptAction from '@ohos.promptAction';
import PreferenceUtil from '../util/PreferencesUtil';
import { preferences } from '@kit.ArkData';

export const Path_Address = 'pages/AddressPage'

@Entry
@Component
struct AddressPage {
  @State addressStr: string = '还未设置收货地址';

  async aboutToAppear(): Promise<void> {
    let v: preferences.ValueType = await PreferenceUtil.getPreferenceValue('addressStr', '')
    if (v != '') {
      this.addressStr = v.toString()
    }
  }

  build() {
    Stack() {
      /*Image($r('app.media.login_bg'))
        .width('100%')
        .height('100%')*/
      Column() {
        Row() {
          Image($r('app.media.back'))
            .width(30)
            .height(30)
            .borderRadius(10)
            .margin({ top: 40, left: 16 })
        }
        .height(100)
        .backgroundColor($r('app.color.qing'))
        .width('100%')
        .onClick(() => {
          router.back()
        })

        // Blank().layoutWeight(1)

        // 欢迎文字
        Text(this.addressStr)
          .fontSize('20fp')
          .fontColor($r('app.color.main'))
          .fontWeight(FontWeight.Bold)
          .margin({ top:50,bottom: 20 })

        TextInput({ placeholder: '请输入地址' })
          .placeholderColor(Color.White)
          .backgroundColor($r('app.color.tint_gray'))
          .padding('12vp')
          .margin('10vp')
          .onChange(data => { // 输入框的值发生变化时，触发回调，data代表输入的内容
            this.addressStr = data;
            console.info('user:' + data)
          }).margin({ left: 20, right: 20, top: 10 })

        // 登录按钮
        Button('确定', { type: ButtonType.Capsule })
          .width('50%')
          .margin({ top: 20, left: 20, right: 20, bottom:150 })
          .backgroundColor($r('app.color.tint_main'))
          .onClick(() => {
            this.loginBtnClick()
          })

      }
      .justifyContent(FlexAlign.Start)
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')

  }

  loginBtnClick() {
    if (this.addressStr == '') {
      promptAction.showToast({
        message: '地址不能为空',
        duration: 1000,
        bottom: '360vp'
      })
      return
    }
    PreferenceUtil.putPreferenceValue('addressStr', this.addressStr)
    promptAction.showToast({
      message: '设置成功',
      duration: 1000,
      bottom: '360vp'
    })
    router.back()
  }
}

