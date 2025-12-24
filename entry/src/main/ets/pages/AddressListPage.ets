import { AxiosResponse } from "@ohos/axios";
import api from "../api/api";
import { PersistenceV2 } from "@kit.ArkUI";
import { MainModel } from "../model/MainModel";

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

interface IUpdateOrderAddress {
  userid: string;
  time: string;
  name: string;
  tel: string;
  province: string;
  city: string;
  county: string;
  addressDetail: string;
}

interface IEditNavParam {
  address?: IAddress;
  from: string;
  time: string;
}

interface ISimpleNavParam {
  from: string;
  time: string;
}

@Builder
function AddressListPageBuilder() {
  AddressListPage()
}

@Entry
@ComponentV2
struct AddressListPage {
  @Local navPathStack: NavPathStack = new NavPathStack();
  @Local mainModel: MainModel = PersistenceV2.connect(MainModel, () => new MainModel("", "", ""))!;
  @Local addressList: IAddress[] = [];
  @Local from: string = "";
  @Local orderTime: string = "";

  @Builder
  titleBar() {
    Row() {
      Text("收货地址").fontSize(20).fontWeight(600)
    }.width("100%").justifyContent(FlexAlign.Center)
  }

  aboutToAppear(): void {
  }

  build() {
    NavDestination() {
      Column() {
        if (this.addressList.length === 0) {
          Column() {
            Text("暂无收货地址").fontSize(16).fontColor("#999")
          }.width("100%").layoutWeight(1).justifyContent(FlexAlign.Center)
        } else {
          List({ space: 10 }) {
            ForEach(this.addressList, (item: IAddress) => {
              ListItem() {
                Row() {
                  Column() {
                    Row() {
                      Text(item.name).fontSize(16).fontWeight(500)
                      Text(item.tel).fontSize(14).margin({ left: 10 }).fontColor("#666")
                      if (item.isDefault) {
                        Text("默认").fontSize(12).fontColor("#F66").margin({ left: 10 })
                          .padding({ left: 5, right: 5, top: 2, bottom: 2 })
                          .border({ width: 1, color: "#F66", radius: 3 })
                      }
                    }
                    Text(item.province + item.city + item.county + item.addressDetail)
                      .fontSize(14).fontColor("#666").margin({ top: 5 })
                  }.alignItems(HorizontalAlign.Start).layoutWeight(1)

                  Column() {
                    Image($r("app.media.startIcon")).width(20).onClick(() => {
                      this.navPathStack.pushPath({
                        name: "addressEdit",
                        param: { address: item, from: this.from, time: this.orderTime } as IEditNavParam
                      })
                    })
                  }
                }.width("100%")
                .padding(15)
                .backgroundColor("#FFF")
                .borderRadius(10)
                .onClick(() => {
                  if (this.from === "order" && this.orderTime) {
                    // 更新订单地址
                    api.post("/api/order/updateOrderAddress", {
                      userid: this.mainModel.userId,
                      time: this.orderTime,
                      name: item.name,
                      tel: item.tel,
                      province: item.province,
                      city: item.city,
                      county: item.county,
                      addressDetail: item.addressDetail
                    } as IUpdateOrderAddress, { headers: { token: this.mainModel.token } }).then((res: AxiosResponse) => {
                      if (res.data.code === "200") {
                        this.navPathStack.pop()
                      }
                    })
                  }
                })
              }
            })
          }.width("95%").margin({ top: 10 }).layoutWeight(1)
        }

        // 添加地址按钮
        Button("+ 添加新地址").width("90%").backgroundColor("#F66").fontColor("#FFF")
          .margin({ bottom: 20 })
          .onClick(() => {
            this.navPathStack.pushPath({
              name: "addressEdit",
              param: { from: this.from, time: this.orderTime } as ISimpleNavParam
            })
          })
      }.width("100%").height("100%").backgroundColor("#F5F5F5")
    }.onReady((context: NavDestinationContext) => {
      this.navPathStack = context.pathStack;
      const param = context.pathInfo.param as Record<string, string>;
      if (param) {
        this.from = param.from || "";
        this.orderTime = param.time || "";
      }
      this.loadAddressList();
    }).onShown(() => {
      this.loadAddressList();
    }).title(this.titleBar())
  }

  loadAddressList() {
    api.get("/api/address/list?userid=" + this.mainModel.userId,
      { headers: { token: this.mainModel.token } }).then((res: AxiosResponse) => {
      if (res.data.code === "200") {
        this.addressList = res.data.data || [];
      }
    })
  }
}
