import { router } from "@kit.ArkUI";
import { promptAction } from "@kit.ArkUI";
import { preferences } from '@kit.ArkData';
import PreferenceUtil from '../util/PreferencesUtil';
import { Path_Index } from './IndexPage';
import { Path_Regist } from './RegistPage';

export const Path_Login = 'pages/LoginPage'

@Entry
@Component
struct Login {
  @State user: string = ''; // 用户名
  @State password: string = ''; // 密码
  @State rememberMe: boolean = false; // 记住我状态

  aboutToAppear(): void {
    // 页面加载时检查是否记住用户
    PreferenceUtil.getPreferenceValue('remember_user', '').then((value: preferences.ValueType) => {
      if (value !== '') {
        this.user = value as string;
        this.rememberMe = true;
      }
    });
  }

  build() {
    Stack() {
      Column() {
        // logo
        Image($r("app.media.app_icon2"))
          .width(100)
          .borderRadius(20)
          .margin({ bottom: '20vp' })


        // 欢迎文字
        Text('账号登录')
          .fontSize('30fp')
          .fontColor(Color.White)
          .fontWeight(FontWeight.Bold)

        // 用户名输入框 - 添加 text 属性绑定
        TextInput({ placeholder: '请输入用户名', text: this.user })
          .inputStyle()
          .maxLength(16)
          .onChange((data: string) => {
            this.user = data;
            console.info('user:' + data)
          })
          .margin({ left: 20, right: 20, top: 20 })

        // 密码输入框 - 保持现有绑定
        TextInput({ placeholder: '请输入密码', text: this.password })
          .type(InputType.Password)
          .inputStyle()
          .onChange((data: string) => {
            this.password = data;
            console.info('password:' + data)
          })
          .margin({ left: 20, right: 20, top: 10 })


        // 记住我选项
        Row() {
          Toggle({ type: ToggleType.Switch, isOn: this.rememberMe })
            .onChange((isOn: boolean) => {
              this.rememberMe = isOn;
            })
          Text('记住我')
            .fontSize('16fp')
            .fontColor(Color.White)
            .margin({ left: 10 })
        }
        .width('100%')
        .justifyContent(FlexAlign.Start)
        .margin({ left: 20, top: 10 })

        // 文字提示
        Row() {
          // Text('短信验证码登录')
          //   .fontSize('16fp')
          //   .fontColor(Color.Blue)
          Text('忘记密码')
            .fontSize('16fp')
            .fontColor(Color.White)
            .margin({ right: 30, top: 10 })
        }
        .width('100%')
        .justifyContent(FlexAlign.End)

        // 登录按钮
        Button('登录', { type: ButtonType.Capsule })
          .width('50%')
          .margin({ top: 20 })
          .backgroundColor($r('app.color.tint_main'))
          .onClick(() => {
            this.loginBtnClick()
          })

        Row() {
          Button('注册',{type:ButtonType.Capsule})
            .fontSize('16fp')
            .fontColor(Color.Red)
            .backgroundColor($r('app.color.tint_main'))
            .onClick(() => {
              this.registBtnClick()
            })
            .width('50%')
        }
        .margin({ top: 15 })


        // 其他
        Row() {
          Blank().height(0.5).layoutWeight(1)
            .backgroundColor($r('app.color.tint_gray'))
            .margin({ left: 10, right: 10 })
          Text('其他登录方式')
            .fontSize('16fp')
            .fontColor(Color.Gray)
          Blank().height(0.5).layoutWeight(1)
            .backgroundColor($r('app.color.tint_gray'))
            .margin({ left: 10, right: 10 })
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
        .margin({ top: 40 })

        // 三个按钮
        Row() {
          Row() {
            Image($r('app.media.huawei')).width(40).height(40)
            Text('华为账号')
          }.layoutWeight(1).alignItems(VerticalAlign.Center).justifyContent(FlexAlign.Center)

          Row() {
            Image($r('app.media.weixin')).width(40).height(40)
            Text('微信')
          }.layoutWeight(1).alignItems(VerticalAlign.Center).justifyContent(FlexAlign.Center)
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceAround)
        .margin('20vp')
      }
      .justifyContent(FlexAlign.End)
      .width('100%')
      .height('100%')
    }
    .backgroundColor(Color.Orange)
    .width('100%')
    .height('100%')
  }


  /**
   * 登录按钮点击事件处理函数
   * 验证用户输入的用户名和密码，并处理记住密码功能
   */
  async loginBtnClick() {
    // 输出调试日志，记录当前尝试登录的用户名
    console.log('尝试登录，用户名:', this.user);

    // 判断用户名和密码是否为空
    if (this.user == '' || this.password == '') {
      // 如果任一字段为空，则显示提示信息并终止登录流程
      promptAction.showToast({
        message: '用户名或密码不能为空',
        duration: 1000,
        bottom: '360vp'
      })
      return
    }

    // 从Preferences中获取存储的用户名，用于验证用户是否存在
    let v: preferences.ValueType = await PreferenceUtil.getPreferenceValue('user_name', '')
    // 输出调试信息，帮助开发者了解数据读取情况
    console.log('从存储中读取的用户名:', v);
    console.log('输入用户名类型:', typeof this.user);
    console.log('存储用户名类型:', typeof v);
    console.log('两者是否严格相等:', v === this.user);
    console.log('两者是否相等:', v == this.user);

    // 检查用户是否已注册（存储中是否有用户名）
    if (v == '') {
      // 如果没有找到存储的用户名，说明用户未注册
      promptAction.showToast({
        message: '您还未注册',
        duration: 1000,
        bottom: '360vp'
      })
      return
    }

    // 验证输入的用户名是否与存储的用户名匹配
    if (v != this.user) {
      // 用户名不匹配，提示错误信息
      promptAction.showToast({
        message: '用户名不正确',
        duration: 1000,
        bottom: '360vp'
      })
      return
    }

    // 从Preferences中获取存储的密码
    let v2: preferences.ValueType = await PreferenceUtil.getPreferenceValue('pwd', '')
    // 验证输入的密码是否与存储的密码匹配
    if (v2 != this.password) {
      // 密码不匹配，提示错误信息
      promptAction.showToast({
        message: '密码不正确',
        duration: 1000,
        bottom: '360vp'
      })
      return
    }

    // 处理记住我功能逻辑
    if (this.rememberMe) {
      // 如果用户选择了"记住我"，则将用户名保存到Preferences中
      PreferenceUtil.putPreferenceValue('remember_user', this.user);
    } else {
      // 如果用户未选择"记住我"，则清空之前保存的用户名
      PreferenceUtil.putPreferenceValue('remember_user', '');
    }

    // 显示登录成功的提示信息
    promptAction.showToast({
      message: '登录成功',
      duration: 1000,
      bottom: '360vp'
    })

    // 跳转到首页，替换当前页面栈
    router.replaceUrl({
      url: Path_Index
    }).catch((err: Error) => {
      // 错误处理（当前为空，可添加错误提示逻辑）
    })
  }


  registBtnClick() {
    router.pushUrl({
      url: Path_Regist
    }).catch((err: Error) => {
      // 错误提示
    })
  }
}

// 添加公共的样式函数
// @Extend装饰器：扩展组件样式
// @Extend(组件描述名称) function 样式名称
// 输入框公共样式函数
@Extend(TextInput)
function inputStyle() {
  .placeholderColor(Color.White)
  .backgroundColor('#4dffffff')
  .padding('12vp')
  .margin('10vp')
}

// 原型按钮公共样式函数
@Extend(Button)
function circleBtnStyle() {
  .width('60vp')
  .height('60vp')
}
