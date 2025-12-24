import SearchBar from '../components/SearchBar';
import api from "../api/api";
import { AxiosResponse } from '@ohos/axios';
import { IGoodsItem } from '../model/CityModel';
import GoodsItem from '../components/GoodsItem';

interface IParam{
  kinds:string;
  brand:string
}
@Builder function SearchPageBuilder(){
  SearchPage()
}
@Entry
@ComponentV2
struct SearchPage {
  @Local navPathStack:NavPathStack=new NavPathStack();
  @Local goodsList:IGoodsItem[]=[];
  @Consumer() navBool:boolean=false;
  @Builder titleBar(){
    SearchBar().margin({left:20})
  }
  build() {
   NavDestination(){
     Column(){
        Grid(){
          ForEach(this.goodsList,(item:IGoodsItem)=>{
            GridItem(){
              GoodsItem({goods:item})
            }
          })
        }.columnsTemplate("1fr 1fr")
       .rowsGap(10)
       .columnsGap(10)
     }
   }.onReady((context:NavDestinationContext)=>{
     this.navPathStack=context.pathStack;
     const param:IParam=JSON.parse(this.navPathStack.getParamByName("search")[0] as string);
     api.get("api/pro/categorybrandprolist",{params:{count:1,limitNum:10,category:param.kinds,brand:param.brand}}).then((res:AxiosResponse)=>{
       this.goodsList=res.data.data;
     })

   }).title(this.titleBar())
   .onBackPressed(()=>{
     this.navBool=false;
     this.navPathStack.pop();
     return true;
   })
  }
}