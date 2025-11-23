import { ValuesBucket } from "@kit.ArkData"


export default interface Food extends ValuesBucket {
  id_: string
  //名称
  name: string
  //库存
  stock: number
  //价格
  price: number
  //描述
  des: string
  //图片id
  icon_id: number
}

//表示食品分类信息
export class Category {
  name: string = '';  // 分类名称
  logo_id: number = 10   // 分类Logo图片资源ID
  foodList: Food[] = []   // 该分类下的食品列表
}



