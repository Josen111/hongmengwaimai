export class ShopBean {
  id?: string;           // 商店唯一标识符
  name?: string;         // 商店名称
  address?: string;      // 商店地址
  rate?: string;         // 商店评分
  comment?: string;      // 评论数量
  icon?: Resource;       // 商店图标资源
  backgroud_img?: Resource; // 商店背景图片资源
}

export interface ItemType {
  id?: number;                    // 项目唯一ID
  title?: string | Resource;      // 项目标题，支持字符串或资源类型
  img?: string | Resource;        // 项目图片，支持路径或资源类型
}


// 修改 entry/src/main/ets/modle/types.ets 中的 GoodsType 类

export class GoodsType {
  id: number = 0;              // 商品ID
  img_id: number = 0;          // 图片资源ID
  title: string = '';          // 商品标题
  desc: string = '';           // 商品简短描述
  goods_desc: string = '';     // 商品详细描述
  comment: number = 0;         // 评论数
  rate: number = 0;            // 评分
  real_price: number = 0;      // 实际价格
  sub_price: number = 0;       // 原价格/折扣价
  is_selected?: number = 0;    // 是否选中状态，可选属性
}


export class RouteParam {
  content?: Object;    // 路由传递的内容数据，可选属性
}