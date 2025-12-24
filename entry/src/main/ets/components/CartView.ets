import { MainModel, ICartListItem, CartListItem } from "../model/MainModel"
import { PersistenceV2 } from "@kit.ArkUI"
import api from "../api/api";
import { AxiosResponse } from "@ohos/axios";
import CartItem from "./CartItem";
import { IGoodsItem } from "../model/CityModel";
import GoodsItem from "./GoodsItem";

interface ICartData {
  userid: string;
}

interface IChangeNum {
  cartid: string;
  num: number;
}
interface IRemoveItem{
  cartid:string;
}
interface IFlagItem{
  cartid:string;
  flag:boolean;
}
interface IAllChecked{
  userid:string;
  type:boolean;
}
interface IAddOrder{
  userid:string;
}
interface IOrderParam{
  time:string;
}
@ComponentV2
export default struct CartView {
  @Local mainModel: MainModel = PersistenceV2.connect(MainModel, () => new MainModel("", "", ""))!;
  @Consumer() navPathStack: NavPathStack = new NavPathStack();
  @Local shoppingList: CartListItem[] = [];
  @Local goodsList:IGoodsItem[]=[];
  @Local checkedAll:boolean=false;
  @Builder
  cartClear(noLogin: boolean) {
    Flex({ direction: FlexDirection.Column, alignItems: ItemAlign.Center }) {
      Column() {
        Image($r("app.media.cart")).width(50)
      }
      .width(100)
      .height(100)
      .borderRadius(100)
      .backgroundColor("#F77")
      .justifyContent(FlexAlign.Center)

      Row() {
        if (noLogin) {
          Text("登录").onClick(() => {
            this.navPathStack.pushPath({ name: "login" })
          }).fontColor("#F77")
          Text("后可同步购物车商品")
        } else {
          Text("购物车空空如也")
          Button("立即购物").backgroundColor("#ffcc00").fontColor("#FFF")
        }
      }.margin({ top: 20 })
    }.width("100%")
    .margin({ top: 20 })
  }

  @Builder footBar(){
    Flex({direction:FlexDirection.Row,justifyContent:FlexAlign.SpaceBetween,alignItems:ItemAlign.Center}){
      Column(){
       Row(){
         Checkbox({ name: 'all', group: 'allGroup' })
           .select(this.checkedAll)
           .selectedColor(0x0000FF)
           .shape(CheckBoxShape.CIRCLE)
           .onChange((value: boolean) => {
              api.post("/api/cart/selectall",{userid:this.mainModel.userId,type:value} as IAllChecked,{headers:{token:this.mainModel.token}}).then((res:AxiosResponse)=>{
                if (res.data.code === "200") {
                  this.getCartList();
                }
              })
           }).margin({left:10,right:10})
         Text("全选")
       }
      }
      Column(){
        Row(){
          Text("总计:￥"+this.shoppingList.reduce((value:number,item:CartListItem)=>{
            if(item.flag){
              value+=item.num*item.originprice
            }
            return value;
          },0))
          Button("结算("+this.shoppingList.filter((item:CartListItem)=>item.flag).length+")").backgroundColor("#ff6666").fontColor("#FFF")
            .margin({left:10,right:10})
            .onClick(()=>{
              const checkedCount = this.shoppingList.filter((item:CartListItem)=>item.flag).length;
              if(checkedCount === 0){
                AlertDialog.show({message:"请选择要结算的商品"});
                return;
              }
              // 创建订单
              api.post("/api/order/addOrder",{userid:this.mainModel.userId} as IAddOrder,{headers:{token:this.mainModel.token}}).then((res:AxiosResponse)=>{
                if(res.data.code === "200"){
                  this.navPathStack.pushPath({name:"orderConfirm",param:{time:res.data.time} as IOrderParam});
                }
              })
            })
        }
      }
    }.backgroundColor("#FFF")
    .width("100%")
    .height(60)
  }
  aboutToAppear(): void {
    this.getCartList();
    this.getGoodsList();
  }

  build() {
   List(){
     ListItemGroup({ footer: this.footBar() }){
       ListItem(){

           Flex({ direction: FlexDirection.Column }) {
             // 头部
             Row() {
               Text("购物车").width("100%").textAlign(TextAlign.Center).fontSize(20)
             }.padding({ top: 20, bottom: 20 })
             .backgroundColor("#FFF")
             .width("100%")

             // 购物车部分
             if (!this.mainModel.token) {
               this.cartClear(true);
             } else if (this.shoppingList.length === 0) {
               this.cartClear(false)
             } else {
               List({ space: 10 }) {
                 ForEach(this.shoppingList, (item: ICartListItem) => {
                   CartItem({
                     goods: item, changeNum: (num: number, cartid: string) => {
                       this.changeNum(cartid, num)
                     }, removeItem: (cartid: string) => {
                       this.removeItem(cartid)
                     },checkedItem:(cartid:string,checked:boolean)=>{
                       this.checkedItem(cartid,checked);
                     }
                   })
                 })
               }
             }

             //   猜你喜欢
             Row(){
               Text("猜你喜欢").fontSize(25).width("100%").textAlign(TextAlign.Center)
             }.width("100%")
             .margin({top:20,bottom:20})

             //   商品列表
             Grid(){
               ForEach(this.goodsList,(item:IGoodsItem)=>{
                 GridItem(){
                   GoodsItem({goods:item})
                 }
               })
             }.columnsTemplate("1fr 1fr")
             .columnsGap(10)
             .rowsGap(10)
           }
         }
       }
   }.sticky(StickyStyle.Footer)
  }

  checkedItem(cartid:string,flag:boolean){
      api.post("/api/cart/selectone",{cartid,flag} as IFlagItem,{headers:{token:this.mainModel.token}}).then((res:AxiosResponse)=>{
        if (res.data.code === "200") {
          this.getCartList();
        }
      })
  }

  changeNum(cartid: string, num: number) {
    api.post("/api/cart/updatenum", { cartid, num } as IChangeNum, { headers: { token: this.mainModel.token } })
      .then((res: AxiosResponse) => {
        if (res.data.code === "200") {
          this.getCartList();
        }
      })
  }

  removeItem(cartid: string) {
    api.post("/api/cart/remove",{cartid} as IRemoveItem,{headers:{token:this.mainModel.token}}).then((res:AxiosResponse)=>{
      if (res.data.code === "200") {
        this.getCartList();
      }
    })
  }

  getCartList() {
    if (this.mainModel.token) {
      api.post("/api/cart/list", { userid: this.mainModel.userId } as ICartData,
        { headers: { token: this.mainModel.token } }).then((res: AxiosResponse) => {
        this.shoppingList = res.data.data.map((item: ICartListItem) => new CartListItem(item));
      })
    }
  }
  getGoodsList(){
    api.get("api/pro/recommendlist?count=1&limitNum=12").then((res:AxiosResponse)=>{
      this.goodsList=res.data.data;
    })
  }
}
