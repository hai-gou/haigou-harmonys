import SettingList from '../components/SettingList';
import { SettingItem, orderList } from '../model/SettingModel';
import api from "../api/api";
import { AxiosResponse } from '@ohos/axios';
import { IGoodsItem, IndexModel } from '../model/CityModel';
import GoodsItem from '../components/GoodsItem';
import { AppStorageV2, PersistenceV2 } from '@kit.ArkUI';
import { MainModel } from '../model/MainModel';

@ComponentV2
export default struct MeView{
  @Consumer() navPathStack:NavPathStack=new NavPathStack()
  @Consumer() navBool:boolean=false;
  @Local indexModel:IndexModel=PersistenceV2.connect(IndexModel,()=>new IndexModel("北京","未登录"))!
  @Local mainModel:MainModel=PersistenceV2.connect(MainModel,()=>new MainModel("","",""))!;
  @Local goodsList:IGoodsItem[]=[]
  aboutToAppear(): void {
    if(!this.mainModel.token){
      this.mainModel.userName="未登录";
    }
    api.get("api/pro/recommendlist?count=1&limitNum=12").then((res:AxiosResponse)=>{
      this.goodsList=res.data.data;
    })
    orderList.addEventHandler(0, (item: SettingItem) => {
      // TODO: 实现订单处理
    }).addEventHandler(1, (item: SettingItem) => {
      // TODO: 实现订单处理
    }).addEventHandler(2, (item: SettingItem) => {
      // TODO: 实现订单处理
    }).addEventHandler(3, (item: SettingItem) => {
      // TODO: 实现订单处理
    })
  }

  build() {
      Scroll(){
        Column() {
          Row() {
            Flex({ justifyContent: FlexAlign.SpaceBetween }) {
              Row() {
                Column() {
                  Image($r("app.media.user")).width(40)
                    .height(40)
                }
                .width(60)
                .height(60)
                .backgroundColor("#FFF")
                .borderRadius(80)
                .justifyContent(FlexAlign.Center)

                Text(this.mainModel.userName).fontSize(20).margin({ left: 10 })
              }.height("100%")
              .margin({ left: 20 })
              .onClick(()=>{
                this.navBool=true;
                this.navPathStack.pushPath({name:"login"})
              })

              Column() {
                Image($r("app.media.settting")).width(35).onClick(()=>{
                  this.navBool=true;
                  this.navPathStack.pushPath({name:"setting"})
                })
              }.justifyContent(FlexAlign.Center)
              .height("100%")
              .margin({ right: 20 })
            }.height(100)
          }


          SettingList({ list: orderList })
          SettingList({ list: orderList })
          SettingList({ list: orderList })

          Grid(){
            ForEach(this.goodsList,(item:IGoodsItem)=>{
              GridItem(){
                GoodsItem({goods:item})
              }
            })
          }.columnsTemplate("1fr 1fr")
          .columnsGap(10)
          .rowsGap(10)
          .padding({left:20,right:20})
        }.width("100%")
      }.linearGradient({
        angle: 0,
        colors: [[0xEEEEEE, 0.7], [0xFF9999, 1.0]]
      })
  }
}
