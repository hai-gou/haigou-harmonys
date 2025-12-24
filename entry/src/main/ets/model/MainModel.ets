@ObservedV2
export class MainModel {
  @Trace userName: string;
  @Trace token: string;
  @Trace userId: string;

  constructor(userName: string, token: string, userId: string) {
    this.userName = userName;
    this.token = token;
    this.userId = userId;
  }
}


export interface ICartListItem {
  cartid: string;
  userid: string;
  num: number;
  flag: boolean;
  img1: string;
  proname: string;
  originprice: number;
  proid: string;
  discount: number
}

@ObservedV2
export class CartListItem {
  @Trace cartid: string;
  @Trace userid: string;
  @Trace num: number;
  @Trace flag: boolean;
  @Trace img1: string;
  @Trace proname: string;
  @Trace originprice: number;
  @Trace proid: string;
  @Trace discount: number

  constructor(item: ICartListItem) {
    this.cartid = item.cartid;
    this.userid = item.userid;
    this.num = item.num;
    this.flag = item.flag;
    this.img1 = item.img1;
    this.originprice = item.originprice
    this.proname = item.proname;
    this.proid = item.proid;
    this.discount = item.discount;
  }
}
