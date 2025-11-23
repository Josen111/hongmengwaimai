import { preferences } from '@kit.ArkData'

//数据持久化
class PreferenceUtil {
  sp_name: string = 'hongmengwaimai';
  // 首选项实例
  private pref: preferences.Preferences | null = null
  private context: Context | null = null;

  /*
    * 初始化preferences实例，为后续的数据持久化操作做准备
    * @context  应用上下文
    * 异步函数
   */
  async init(context: Context) {
    try {
      this.context = context;
      //await 等待 preferences.getPreferences 这个异步操作完成
      this.pref = await preferences.getPreferences(context, this.sp_name)
    } catch (err) {
      console.error('初始化preferences失败:', JSON.stringify(err));
    }
  }

  /*
    * 销毁preferences实例 - 缓存、持久化文件一并销毁
    * @context  应用上下文
   */
  async delPreference(context: Context) {
    try {
      await preferences.deletePreferences(context, this.sp_name)
      console.log(`preferences[${this.sp_name}]销毁成功`)
    } catch (err) {
      console.error(`preferences[${this.sp_name}]销毁失败`)
      console.error('err: ', JSON.stringify(err))
    }
  }

  /*
    * 确保preferences实例已初始化
   */
  private async ensurePreferences(): Promise<boolean> {
    if (this.pref) {
      return true;
    }
    
    if (!this.context) {
      console.error(`preferences[${this.sp_name}]上下文未设置！`);
      return false;
    }
    
    try {
      this.pref = await preferences.getPreferences(this.context, this.sp_name);
      return true;
    } catch (err) {
      console.error('初始化preferences失败:', JSON.stringify(err));
      return false;
    }
  }

  /*
    * 从preferences实例中获取键对应的值
    * @key            健
    * @defaultValue   获取失败时，返回的值
   */
  async getPreferenceValue(key: string, defaultValue: preferences.ValueType): Promise<preferences.ValueType> {
    let value: preferences.ValueType = defaultValue

    // 确保preferences已初始化
    const isReady = await this.ensurePreferences();
    if (!isReady) {
      console.error(`preferences[${this.sp_name}]尚未初始化！`)
      return value
    }

    if (!this.pref) {
      console.error(`preferences[${this.sp_name}]实例为空！`)
      return value
    }

    try {
      value = await this.pref.get(key, defaultValue)
      console.log(`读取preferences[${key} = ${value}]成功`)
    } catch (err) {
      console.error(`读取preferences[${key}]失败 `, JSON.stringify(err))
    }

    return value
  }

  /*
  * 从Preferences实例中写入数据
  * @key        健
  * @value      值
 */
  async putPreferenceValue(key: string, value: preferences.ValueType) {
    // 确保preferences已初始化
    const isReady = await this.ensurePreferences();
    if (!isReady) {
      console.error(`preferences[${this.sp_name}]尚未初始化！`)
      return
    }

    if (!this.pref) {
      console.error(`preferences[${this.sp_name}]实例为空！`)
      return
    }

    try {
      await this.pref.put(key, value)
      // 持久化
      await this.pref.flush()
      console.log(`保存preferences[${key} = ${value}]成功`)
    } catch (err) {
      console.error(`保存preferences[${key} = ${value}]失败`, JSON.stringify(err))
    }
  }
}

const preferenceUtil = new PreferenceUtil()

export default preferenceUtil as PreferenceUtil