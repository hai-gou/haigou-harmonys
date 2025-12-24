import { AxiosResponse } from "@ohos/axios";
import api from "../api/api";
import { IBrandItem } from "../model/CityModel";
import { http } from "@kit.NetworkKit";
import Utils from "../utils/Utils";
import SearchBar from "./SearchBar";

@ComponentV2
export default struct KindsView{
  @Param @Require tabsController:TabsController
  @Local kindsList:string[]=[];
  @Local brandList:IBrandItem[]=[]
  @Local currentKinds:string=""
  @Consumer() navPathStack:NavPathStack=new NavPathStack()
  @Consumer() navBool:boolean=false;


  aboutToAppear(): void {
    api.get("api/pro/categorylist").then((res:AxiosResponse)=>{
      this.kindsList=res.data.data;
      this.currentKinds=this.kindsList[0];
      api.get("/api/pro/categorybrandlist?category="+encodeURIComponent(this.kindsList[0])+"&time="+Date.now()).then((res:AxiosResponse)=>{
        this.brandList=res.data.data;
      })
    })
  }

    build(){
      Column(){
        // 搜索框
        SearchBar();
        Row(){
         //  左侧分类列表
         List({space:5}){
           ForEach(this.kindsList,(item:string)=>{
             ListItem(){
               Text(item.trim())
                 .width("100%")
                 .textAlign(TextAlign.Center)
                 .maxLines(2)
                 .textOverflow({overflow:TextOverflow.Ellipsis})
             }.width("100%")
             .height(40)
             .backgroundColor("#eee")
             .onClick(()=>{
               // encodeURIComponent 将中文、全角字符转换为URI字符串
               api.get("/api/pro/categorybrandlist?category="+encodeURIComponent(item)+"&time="+Date.now()).then((res:AxiosResponse)=>{
                 this.currentKinds=item;
                 this.brandList=res.data.data;
               })
             })
           })
         }.width("30%")
         //  右侧实际内容
         Column(){
            Grid(){
              ForEach(this.brandList,(item:IBrandItem)=>{
                GridItem(){
                  Text(item.brand)
                    .width("100%")
                    .textAlign(TextAlign.Center)

                }.width("100%")
                .height(80)
                .backgroundColor(Utils.randomColor()+"99")
                .onClick(()=>{
                    this.navPathStack.pushPath({name:"search",param:JSON.stringify({brand:item.brand,kinds:this.currentKinds})})
                  this.navBool=true;
                })

              })
            }.columnsTemplate("1fr 1fr 1fr 1fr")
           .rowsGap(10)
           .columnsGap(10)
         }.width("70%")
          .padding(10)
        }.margin({top:10})
      }.width("100%")
      .height("100%")
      .backgroundColor("white")
    }
}