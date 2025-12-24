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

interface IAddressData {
  addressid?: string;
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

interface IDeleteAddress {
  addressid: string;
}

@Builder
function AddressEditPageBuilder() {
  AddressEditPage()
}

@Entry
@ComponentV2
struct AddressEditPage {
  @Local navPathStack: NavPathStack = new NavPathStack();
  @Local mainModel: MainModel = PersistenceV2.connect(MainModel, () => new MainModel("", "", ""))!;
  @Local isEdit: boolean = false;
  @Local addressid: string = "";
  @Local name: string = "";
  @Local tel: string = "";
  @Local province: string = "";
  @Local city: string = "";
  @Local county: string = "";
  @Local addressDetail: string = "";
  @Local isDefault: boolean = false;
  @Local from: string = "";
  @Local orderTime: string = "";

  @Builder
  titleBar() {
    Row() {
      Text(this.isEdit ? "编辑地址" : "新增地址").fontSize(20).fontWeight(600)
    }.width("100%").justifyContent(FlexAlign.Center)
  }

  build() {
    NavDestination() {
      Column() {
        Column() {
          // 收货人
          Row() {
            Text("收货人").width(80).fontSize(16)
            TextInput({ placeholder: "请输入收货人姓名", text: this.name })
              .layoutWeight(1)
              .onChange((value: string) => {
                this.name = value
              })
          }.width("100%").padding(15).backgroundColor("#FFF")

          Divider().color("#EEE")

          // 手机号
          Row() {
            Text("手机号").width(80).fontSize(16)
            TextInput({ placeholder: "请输入手机号", text: this.tel })
              .type(InputType.PhoneNumber)
              .maxLength(11)
              .layoutWeight(1)
              .onChange((value: string) => {
                this.tel = value
              })
          }.width("100%").padding(15).backgroundColor("#FFF")

          Divider().color("#EEE")

          // 省
          Row() {
            Text("省份").width(80).fontSize(16)
            TextInput({ placeholder: "请输入省份", text: this.province })
              .layoutWeight(1)
              .onChange((value: string) => {
                this.province = value
              })
          }.width("100%").padding(15).backgroundColor("#FFF")

          Divider().color("#EEE")

          // 市
          Row() {
            Text("城市").width(80).fontSize(16)
            TextInput({ placeholder: "请输入城市", text: this.city })
              .layoutWeight(1)
              .onChange((value: string) => {
                this.city = value
              })
          }.width("100%").padding(15).backgroundColor("#FFF")

          Divider().color("#EEE")

          // 区
          Row() {
            Text("区县").width(80).fontSize(16)
            TextInput({ placeholder: "请输入区县", text: this.county })
              .layoutWeight(1)
              .onChange((value: string) => {
                this.county = value
              })
          }.width("100%").padding(15).backgroundColor("#FFF")

          Divider().color("#EEE")

          // 详细地址
          Row() {
            Text("详细地址").width(80).fontSize(16)
            TextInput({ placeholder: "请输入详细地址", text: this.addressDetail })
              .layoutWeight(1)
              .onChange((value: string) => {
                this.addressDetail = value
              })
          }.width("100%").padding(15).backgroundColor("#FFF")

          Divider().color("#EEE")

          // 设为默认
          Row() {
            Text("设为默认地址").fontSize(16)
            Toggle({ type: ToggleType.Switch, isOn: this.isDefault })
              .onChange((isOn: boolean) => {
                this.isDefault = isOn
              })
          }.width("100%").padding(15).backgroundColor("#FFF").justifyContent(FlexAlign.SpaceBetween)
        }.width("95%").margin({ top: 10 }).borderRadius(10).clip(true)

        Blank()

        // 保存按钮
        Button("保存").width("90%").backgroundColor("#F66").fontColor("#FFF")
          .margin({ bottom: 20 })
          .onClick(() => {
            if (!this.name || !this.tel || !this.province || !this.city || !this.county || !this.addressDetail) {
              AlertDialog.show({ message: "请填写完整信息" })
              return
            }
            if (!/^1[3-9]\d{9}$/.test(this.tel)) {
              AlertDialog.show({ message: "请输入正确的手机号" })
              return
            }
            this.saveAddress()
          })

        // 删除按钮（编辑模式）
        if (this.isEdit) {
          Button("删除地址").width("90%").backgroundColor("#FFF").fontColor("#F66")
            .border({ width: 1, color: "#F66" })
            .margin({ bottom: 20 })
            .onClick(() => {
              AlertDialog.show({
                message: "确定删除此地址？",
                primaryButton: {
                  value: "取消",
                  action: () => {
                  }
                },
                secondaryButton: {
                  value: "删除",
                  action: () => {
                    this.deleteAddress()
                  }
                }
              })
            })
        }
      }.width("100%").height("100%").backgroundColor("#F5F5F5")
    }.onReady((context: NavDestinationContext) => {
      this.navPathStack = context.pathStack;
      const param = context.pathInfo.param as Record<string, Object>;
      if (param) {
        this.from = (param.from as string) || "";
        this.orderTime = (param.time as string) || "";
        if (param.address) {
          const addr = param.address as IAddress;
          this.isEdit = true;
          this.addressid = addr.addressid;
          this.name = addr.name;
          this.tel = addr.tel;
          this.province = addr.province;
          this.city = addr.city;
          this.county = addr.county;
          this.addressDetail = addr.addressDetail;
          this.isDefault = addr.isDefault;
        }
      }
    }).title(this.titleBar())
  }

  saveAddress() {
    const data: IAddressData = {
      userid: this.mainModel.userId,
      name: this.name,
      tel: this.tel,
      province: this.province,
      city: this.city,
      county: this.county,
      addressDetail: this.addressDetail,
      isDefault: this.isDefault
    }

    if (this.isEdit) {
      data.addressid = this.addressid;
      api.post("/api/address/update", data, { headers: { token: this.mainModel.token } })
        .then((res: AxiosResponse) => {
          if (res.data.code === "200") {
            this.afterSave()
          }
        })
    } else {
      api.post("/api/address/add", data, { headers: { token: this.mainModel.token } })
        .then((res: AxiosResponse) => {
          if (res.data.code === "200") {
            this.afterSave()
          }
        })
    }
  }

  afterSave() {
    // 如果是从订单页面来的，更新订单地址
    if (this.from === "order" && this.orderTime) {
      api.post("/api/order/updateOrderAddress", {
        userid: this.mainModel.userId,
        time: this.orderTime,
        name: this.name,
        tel: this.tel,
        province: this.province,
        city: this.city,
        county: this.county,
        addressDetail: this.addressDetail
      } as IUpdateOrderAddress, { headers: { token: this.mainModel.token } }).then(() => {
        this.navPathStack.pop()
      })
    } else {
      this.navPathStack.pop()
    }
  }

  deleteAddress() {
    api.post("/api/address/delete", { addressid: this.addressid } as IDeleteAddress, { headers: { token: this.mainModel.token } })
      .then((res: AxiosResponse) => {
        if (res.data.code === "200") {
          this.navPathStack.pop()
        }
      })
  }
}
