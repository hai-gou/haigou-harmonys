import { AxiosResponse } from "@ohos/axios";
import api from "../api/api";
import { ICity, ICityList, IndexModel } from "../model/CityModel";
import { AppStorageV2, PersistenceV2 } from "@kit.ArkUI";

@Builder function CityPageBuilder(){
  CityPage()
}
@Entry
@ComponentV2
struct CityPage {
  @Local navPathStack:NavPathStack=new NavPathStack();
  @Consumer() navBool:boolean=false;
  @Local cityList:ICityList[]=[];
  @Local scroller:Scroller=new Scroller();
  @Local selectIndex:number=0;
  @Local indexModel:IndexModel=PersistenceV2.connect(IndexModel,()=>new IndexModel("北京","未登录"))!;
  @Builder titleBar(){
    Column(){
        Text("城市选择").fontSize(25).fontWeight(600)
          .lineHeight(40).margin({top:10})
    }.width("80%")
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  listHeader(title: string) {
    Text(title)
      .fontSize(30)
      .padding({ left: 20 })
      .backgroundColor("#CCC")
      .width("100%")
      .height(40)
      .lineHeight(40)
  }
  aboutToAppear(): void {
    api.get("/city/sortCity.json").then((res:AxiosResponse)=>{
      this.cityList=res.data;
    })
  }
  build() {
    NavDestination(){
      Stack({alignContent:Alignment.End}){
        List({ space: 5, scroller: this.scroller }) {
          ForEach(this.cityList, (item: ICityList) => {
            ListItemGroup({ header: this.listHeader(item.letter) }) {
              ForEach(item.data, (city: ICity) => {
                ListItem() {
                  Row() {
                    Text(city.name)
                      .margin({ left: 10 })
                      .fontSize(25)
                  }.height(50)
                  .width("100%")
                }.onClick(()=>{
                  this.indexModel.city=city.name;
                  this.navBool=false;
                  this.navPathStack.pop();
                })
              })
            }.divider({
              strokeWidth: 1,
              color: "#CCC",
              startMargin: 35,
              endMargin: 0
            })
          })
        }.sticky(StickyStyle.Header)
        .height("100%")
        .onScrollStop(() => {
          let height: number = 0;
          for (let i = 0; i < this.cityList.length; i++) {
            height += this.cityList[i].data.length * 50 + 40
            if (this.scroller.currentOffset().yOffset <= height) {
              this.selectIndex = i;
              return;
            }
          }
        })

        AlphabetIndexer({ arrayValue: this.cityList.map((item:ICityList)=>item.letter), selected: 0 })
          .selected(this.selectIndex)
      }
    }.onReady((context:NavDestinationContext)=>{
      this.navPathStack=context.pathStack;
    }).onBackPressed(()=>{
      this.navBool=false;
      return true;
    }).title(this.titleBar())

  }
}