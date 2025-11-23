
export default class OrderBean {
  id: number | null
  //订单状态，0未支付、1已支付
  state: number
  //订单编号
  order_code: string
  //总价
  total_price: number
  //积分
  score: number
  //子商品id数组
  goods_ids: string
  //餐厅名称
  shop_name: string
  //订单图片id
  img_id: number
  //创建日期
  date_added: string
  //时间戳
  timestamp: number
}





