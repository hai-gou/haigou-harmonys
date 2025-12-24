@ObservedV2
export class SettingItem{
  @Trace public  name:string;
  @Trace public icon:string;
  @Trace public eventHandler?:(item:SettingItem)=>void;
  constructor(name:string,icon:string) {
    this.name=name;
    this.icon=icon;
  }
}

@ObservedV2
export class OrderList extends Array<SettingItem>{
  public addEventHandler(index:number,eventHandler:(item:SettingItem)=>void):OrderList
  {
    this[index].eventHandler=eventHandler;
    return this;
  }
}

export  const orderList:OrderList=new OrderList();
orderList.push(...[
  new SettingItem("待付款","app.media.cart"),
  new SettingItem("待收货","app.media.cart"),
  new SettingItem("退还/售后","app.media.cart"),
  new SettingItem("全部订单","app.media.cart")
])

@ObservedV2
export class UserSettingItem{
    @Trace public leftText:string;
    @Trace public rightText:string;
    @Trace public action:(item:UserSettingItem)=>void;
    constructor(leftText:string,action:(item:UserSettingItem)=>void,rightText:string="") {
      this.leftText=leftText;
      this.rightText=rightText;
      this.action=action;
    }
}