// 导入页面路由模块
import { router } from "@kit.ArkUI";
// 导入弹窗
import { promptAction } from "@kit.ArkUI";
import PreferenceUtil from '../util/PreferencesUtil';

export const Path_Regist = 'pages/RegistPage'

@Entry
@Component
struct RegistPage {
  @State userName: string = '';
  @State password: string = '';
  @State confirmPassword: string = '';
  @State email: string = '';
  @State phone: string = '';
  @State gender: string = 'male';
  @State hobbies: string[] = [];
  @State hobbyOptions: string[] = ['阅读', '运动', '音乐', '游戏', '旅行'];

  build() {
    Stack() {   //实现层叠布局
      
      Scroll() {
        Column() {
          Row() {
            Image($r('app.media.back'))
              .width(30)
              .height(30)
              .borderRadius(10)
              .margin({ top: 40, left: 16 })
          }
          .width('100%')
          .justifyContent(FlexAlign.Start)
          .onClick(() => {
            router.back()
          })

          Blank().layoutWeight(1)

          Image($r("app.media.app_icon2"))
            .width(80)
            .height(80)
            .borderRadius(25)
            .margin({ bottom: '20vp', top: 40 })

          Text('用户注册')
            .fontSize('24fp')
            .fontColor(Color.White)
            .fontWeight(FontWeight.Bold)
            .margin({ bottom: 30 })

          Column() {
            this.buildForm()
            
            Button('注册', { type: ButtonType.Capsule })
              .width('80%')
              .margin({ top: 30, bottom: 50 })
              .backgroundColor($r('app.color.tint_main'))
              .onClick(() => {
                this.handleSubmit()
              })
          }
          .width('90%')
          .backgroundColor('#4dffffff')
          .borderRadius(20)
          .padding(20)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
      }
      .scrollable(ScrollDirection.Vertical)
    }
    .backgroundColor(Color.Orange)
    .width('100%')
    .height('100%')
  }

  @Builder
  buildForm() {
    // 用户名输入
    TextInput({ placeholder: '用户名（4-16字符）', text: this.userName })
      .inputStyle()
      .maxLength(16)
      .onChange((value: string) => {
        this.userName = value;
      })

    // 密码输入
    TextInput({ placeholder: '密码（6-20字符）', text: this.password })
      .type(InputType.Password)
      .inputStyle()
      .maxLength(20)
      .onChange((value: string) => {
        this.password = value;
      })

    // 确认密码输入
    TextInput({ placeholder: '确认密码', text: this.confirmPassword })
      .type(InputType.Password)
      .inputStyle()
      .maxLength(20)
      .onChange((value: string) => {
        this.confirmPassword = value;
      })

    // 邮箱输入
    TextInput({ placeholder: '电子邮箱', text: this.email })
      .inputStyle()
      .type(InputType.Email)
      .onChange((value: string) => {
        this.email = value;
      })

    // 手机号码输入
    TextInput({ placeholder: '手机号码（可选）', text: this.phone })
      .inputStyle()
      .type(InputType.Number)
      .maxLength(11)
      .onChange((value: string) => {
        this.phone = value;
      })

    // 性别选择
    Column() {
      Text('性别')
        .fontColor(Color.White)
        .fontSize('16fp')
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: 10 })
      
      Row() {
        Radio({ value: 'male', group: 'gender' })
          .onChange((isChecked: boolean) => {
            if (isChecked) this.gender = 'male';
          })
        
        Text('男')
          .fontColor(Color.White)
          .margin({ right: 20 })
        
        Radio({ value: 'female', group: 'gender' })
          .onChange((isChecked: boolean) => {
            if (isChecked) this.gender = 'female';
          })
        
        Text('女')
          .fontColor(Color.White)
      }
      .width('100%')
      .justifyContent(FlexAlign.Start)
    }
    .width('100%')
    .margin({ top: 10 })

    // 兴趣爱好选择
    Column() {
      Text('兴趣爱好')
        .fontColor(Color.White)
        .fontSize('16fp')
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: 10, top: 10 })
      
      Flex({ wrap: FlexWrap.Wrap }) {   //支持换行的弹性布局容器
        ForEach(this.hobbyOptions, (hobby: string, index: number) => {
          Row() {
            Checkbox()
              .onChange((isChecked: boolean) => {
                if (isChecked) {
                  if (!this.hobbies.includes(hobby)) {
                    this.hobbies.push(hobby);
                  }
                } else {
                  this.hobbies = this.hobbies.filter((item: string) => item !== hobby);
                }
              })
            
            Text(hobby)
              .fontColor(Color.White)
              .margin({ right: 15, bottom: 10 })
          }
          .width('50%')
        }, (hobby: string) => hobby)
      }
      .width('100%')
    }
    .width('100%')
  }

  handleSubmit() {
    if (!this.validateForm()) {
      return;
    }

    // 保存用户信息 - 使用用户名作为主要标识
    PreferenceUtil.putPreferenceValue('user_name', this.userName)
      .then(() => {
        console.log('用户名保存成功:', this.userName);
      });
    PreferenceUtil.putPreferenceValue('pwd', this.password)
      .then(() => {
        console.log('密码保存成功');
      });
    // 可选：存储手机号和邮箱信息
    PreferenceUtil.putPreferenceValue('phone', this.phone);
    PreferenceUtil.putPreferenceValue('email', this.email);

    promptAction.showToast({
      message: '注册成功',
      duration: 1000,
      bottom: '360vp'
    });

    router.back();
  }




  validateForm(): boolean {
    // 用户名验证
    if (this.userName.length < 4 || this.userName.length > 16) {
      this.showToast('用户名长度应为4-16个字符');
      return false;
    }

    // 密码验证
    if (this.password.length < 6 || this.password.length > 20) {
      this.showToast('密码长度应为6-20个字符');
      return false;
    }

    // 确认密码验证
    if (this.password !== this.confirmPassword) {
      this.showToast('两次输入的密码不一致');
      return false;
    }

    // 邮箱验证
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    if (!emailRegex.test(this.email)) {
      this.showToast('请输入正确的邮箱格式');
      return false;
    }

    // 手机号验证（如果填写了手机号）
    //test用于测试字符串是否匹配正则表达式模式
    if (this.phone && !/^1[3-9]\d{9}$/.test(this.phone)) {
      this.showToast('请输入正确的手机号格式');
      return false;
    }

    return true;
  }

  showToast(message: string) {
    promptAction.showToast({
      message: message,
      duration: 2000,
      bottom: '360vp'
    });
  }
}

@Extend(TextInput)
function inputStyle() {
  .placeholderColor('#cccccc')
  .fontColor(Color.Black)
  .backgroundColor('#33ffffff')
  .borderRadius(10)
  .padding({ left: 15, right: 15, top: 12, bottom: 12 })
  .margin({ bottom: 15 })
  .width('100%')
}

@Extend(Button)
function circleBtnStyle() {
  .width('60vp')
  .height('60vp')
}