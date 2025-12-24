import { AppStorageV2, PersistenceV2 } from "@kit.ArkUI";
import { IGoodsItem, IndexModel, ISwiperItem } from "../model/CityModel";
import api from "../api/api";
import { AxiosResponse } from "@ohos/axios";
import GoodsItem from "./GoodsItem";
import { MainModel } from "../model/MainModel";

@ComponentV2
export default struct IndexView{
  @Consumer() navPathStack:NavPathStack=new NavPathStack();
  @Consumer() navBool:boolean=false;
  @Consumer("currentIndex") selectIndex: number = 0;
  @Param @Require tabsController:TabsController
  @Consumer() indexModel:IndexModel=PersistenceV2.connect(IndexModel,()=>new IndexModel("北京","未登录"))!;
  @Local swiperController1:SwiperController=new SwiperController();
  @Local swiperController2:SwiperController=new SwiperController();
  @Local mainModel:MainModel=PersistenceV2.connect(MainModel,()=>new MainModel("","",""))!;
  @Local swiperList:ISwiperItem[][]=[[{icon:"app.media.home",name:"充值缴费"},{icon:"app.media.home",name:"9.9元拼"},{icon:"app.media.home",name:"领券"},{icon:"app.media.home",name:"领津贴"},{icon:"app.media.home",name:"Plush会员"}],
    [{icon:"app.media.home",name:"充值缴费1"},{icon:"app.media.home",name:"9.9元拼1"},{icon:"app.media.home",name:"领券1"},{icon:"app.media.home",name:"领津贴1"},{icon:"app.media.home",name:"Plush会员1"}]
  ];
  @Local goodsList:IGoodsItem[]=[];
  aboutToAppear(): void {
    api.get("/api/pro/seckilllist?count=1&limitNum=6").then((res:AxiosResponse)=>{
      this.goodsList=res.data.data;
      // console.log("xietian",JSON.stringify(res.data))
    })
  }
    build(){
      Column(){
        Scroll(){
          Column(){
            Row(){
              Text(this.indexModel.city).fontColor("white").margin({left:5}).onClick(()=>{
                this.navPathStack.pushPath({name:"city"})
                this.navBool=true;
              })
              Stack({alignContent:Alignment.Start}){
                TextInput({placeholder:"投影仪"}).width("100%")
                  .backgroundColor("white")
                  .height(30)
                  .padding({left:25,top:5,bottom:5})

                Image($r("app.media.searchIcon")).width(15)
                  .margin({left:5})
              }.height(50)
              .width("73%")
              .margin({left:10})
              Text("我的").margin({left:10}).fontColor("white").onClick(()=>{
                this.selectIndex=3;
                this.tabsController.changeIndex(3);
              })
            }.width("100%")
            .backgroundColor("#FF6677")
            Row(){
              Swiper(this.swiperController1){
                ForEach(["a","b","c","d","e"],(item:string)=>{
                  Column(){
                    Image($r("app.media."+item)).width("100%").height(120);
                  }
                })
              }
              .borderRadius(20)
            }.width("100%")
            .padding(10)
            .backgroundColor("#FF6677")
            Row(){
              Swiper(this.swiperController2){
                ForEach(this.swiperList,(item:ISwiperItem[])=>{
                  Row(){
                    ForEach(item,(swiperItem:ISwiperItem)=>{
                      Column(){
                        Image($r(swiperItem.icon)).width(30)
                        Text(swiperItem.name).fontSize(14)
                      }.width("20%")
                    })
                  }.width("100%")
                })
              }.width("90%")
              .backgroundColor("white")
              .borderRadius(20)
              .height(100)
              .margin({top:10})
            }
            Row(){
              Column({space:10}){
                Text("嗨购秒杀").fontColor("white")
                Text("显示秒杀").fontColor("white")
                Text("去抢购").backgroundColor("white")
              }.padding({left:10,right:10})
              Column(){
                List(){
                  ForEach(this.goodsList,(item:IGoodsItem)=>{
                    ListItem(){
                      Column(){
                        Image(item.img1).width(50).height(60)
                        Text("￥"+item.originprice).fontColor("red")
                      }.width(70)
                      .padding({top:10,bottom:10})
                    }
                  })
                }.listDirection(Axis.Horizontal)

              }.width("73%")
              .backgroundColor("white")
              .borderRadius(20)
              .height("90%")
            }
            .borderRadius(20)
            .width("90%")
            .height(100)
            .margin({top:10})
            .backgroundColor("red")

            Grid(){
              ForEach(this.goodsList,(item:IGoodsItem)=>{
                GridItem(){
                  GoodsItem({goods:item})
                }
              })
            }.columnsTemplate("1fr 1fr")
            .rowsGap(20)
            .margin({top:20})
            .width("100%")
          }
        }
      }.width("100%")
      .height("100%")
    }
}