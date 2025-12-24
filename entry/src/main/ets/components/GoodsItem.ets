import { IGoodsItem } from "../model/CityModel"

@ComponentV2
export default struct GoodsItem{
    @Param @Require goods:IGoodsItem;
    @Consumer() navPathStack:NavPathStack=new NavPathStack();
    @Consumer() navBool:boolean=false;
    build(){
      Column(){
        Row(){
          Image(this.goods.img1).width(60)
            .height(120)
        }
        Row(){
          Text(this.goods.proname)
            .maxLines(2)
            .textOverflow({overflow:TextOverflow.Ellipsis})
        }
        Row(){
          Text("￥"+this.goods.originprice.toString())
            .fontColor("red")
            .textAlign(TextAlign.Start).width("100%")
        }
      }.height(200)
      .width("90%")
      .backgroundColor("white")
      .borderRadius(20)
      .padding({top:10,right:10,bottom:10,left:10})
      .onClick(()=>{
        this.navBool=true;
        this.navPathStack.pushPathByName("goodsInfo",JSON.stringify(this.goods))
      })
    }
}