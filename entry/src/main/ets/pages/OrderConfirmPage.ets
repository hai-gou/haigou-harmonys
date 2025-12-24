import { AxiosResponse } from "@ohos/axios";
import api from "../api/api";
import { PersistenceV2 } from "@kit.ArkUI";
import { MainModel } from "../model/MainModel";

interface IOrderItem {
  orderid: string;
  userid: string;
  proid: string;
  proname: string;
  img1: string;
  originprice: number;
  discount: number;
  num: number;
  status: number;
  time: string;
  name: string;
  tel: string;
  province: string;
  city: string;
  county: string;
  addressDetail: string;
}

interface IAddress {
  addressid: string;
  userid: string;
  name: string;
  tel: string;
  province: string;
  city: string;
  county: string;
  addressDetail: string;
  isDefault: boolean;
}

interface INavParam {
  from: string;
  time: string;
}

@Builder
function OrderConfirmPageBuilder() {
  OrderConfirmPage()
}

@Entry
@ComponentV2
struct OrderConfirmPage {
  @Local navPathStack: NavPathStack = new NavPathStack();
  @Local mainModel: MainModel = PersistenceV2.connect(MainModel, () => new MainModel("", "", ""))!;
  @Local orderTime: string = "";
  @Local orderList: IOrderItem[] = [];
  @Local address: IAddress | null = null;
  @Local hasAddress: boolean = false;

  @Builder
  titleBar() {
    Row() {
      Text("确认订单").fontSize(20).fontWeight(600)
    }.width("100%").justifyContent(FlexAlign.Center)
  }

  aboutToAppear(): void {
  }

  build() {
    NavDestination() {
      Column() {
        // 收货地址
        Column() {
          if (this.hasAddress && this.address) {
            Row() {
              Column() {
                Row() {
                  Text(this.address.name).fontSize(16).fontWeight(500)
                  Text(this.address.tel).fontSize(14).margin({ left: 10 }).fontColor("#666")
                }
                Text(this.address.province + this.address.city + this.address.county + this.address.addressDetail)
                  .fontSize(14).fontColor("#666").margin({ top: 5 })
              }.alignItems(HorizontalAlign.Start).layoutWeight(1)

              Image($r("app.media.startIcon")).width(20).onClick(() => {
                this.navPathStack.pushPath({ name: "addressList", param: { from: "order", time: this.orderTime } as INavParam })
              })
            }.width("100%").padding(15).backgroundColor("#FFF").borderRadius(10)
          } else {
            Row() {
              Text("请添加收货地址").fontSize(16).fontColor("#999")
              Image($r("app.media.startIcon")).width(20)
            }.width("100%")
            .padding(15)
            .backgroundColor("#FFF")
            .borderRadius(10)
            .justifyContent(FlexAlign.SpaceBetween)
            .onClick(() => {
              this.navPathStack.pushPath({ name: "addressEdit", param: { from: "order", time: this.orderTime } as INavParam })
            })
          }
        }.width("95%").margin({ top: 10 })

        // 商品列表
        List({ space: 10 }) {
          ForEach(this.orderList, (item: IOrderItem) => {
            ListItem() {
              Row() {
                Image(item.img1).width(80).height(80).borderRadius(5)
                Column() {
                  Text(item.proname).fontSize(14).maxLines(2).textOverflow({ overflow: TextOverflow.Ellipsis })
                  Row() {
                    Text("￥" + item.originprice).fontSize(16).fontColor("#F66")
                    Text("x" + item.num).fontSize(14).fontColor("#999")
                  }.width("100%").justifyContent(FlexAlign.SpaceBetween).margin({ top: 10 })
                }.layoutWeight(1).alignItems(HorizontalAlign.Start).margin({ left: 10 })
              }.width("100%").padding(10).backgroundColor("#FFF").borderRadius(10)
            }
          })
        }.width("95%").margin({ top: 10 }).layoutWeight(1)

        // 底部结算栏
        Row() {
          Column() {
            Text("合计: ￥" + this.orderList.reduce((sum: number, item: IOrderItem) => {
              return sum + item.originprice * item.num;
            }, 0).toFixed(2)).fontSize(18).fontColor("#F66")
          }

          Button("提交订单").backgroundColor("#F66").fontColor("#FFF").onClick(() => {
            if (!this.hasAddress) {
              AlertDialog.show({ message: "请先添加收货地址" })
              return
            }
            // 删除购物车已选商品
            api.get("/api/order/deleteCartItem?userid=" + this.mainModel.userId,
              { headers: { token: this.mainModel.token } }).then((res: AxiosResponse) => {
              if (res.data.code === "200") {
                AlertDialog.show({
                  message: "订单提交成功",
                  confirm: {
                    value: "确定",
                    action: () => {
                      this.navPathStack.pop()
                    }
                  }
                })
              }
            })
          })
        }.width("100%")
        .padding({ left: 15, right: 15, top: 10, bottom: 10 })
        .backgroundColor("#FFF")
        .justifyContent(FlexAlign.SpaceBetween)
      }.width("100%").height("100%").backgroundColor("#F5F5F5")
    }.onReady((context: NavDestinationContext) => {
      this.navPathStack = context.pathStack;
      const param = context.pathInfo.param as Record<string, string>;
      if (param && param.time) {
        this.orderTime = param.time;
        this.loadOrderInfo();
      }
    }).onShown(() => {
      if (this.orderTime) {
        this.loadOrderInfo();
      }
    }).title(this.titleBar())
  }

  loadOrderInfo() {
    api.get("/api/order/confirmOrder?userid=" + this.mainModel.userId + "&time=" + this.orderTime,
      { headers: { token: this.mainModel.token } }).then((res: AxiosResponse) => {
      if (res.data.code === "200") {
        this.orderList = res.data.data || [];
        this.hasAddress = res.data.flag || false;
        if (this.hasAddress && res.data.address) {
          this.address = res.data.address as IAddress;
        }
      }
    })
  }
}
