import { ICartListItem } from "../model/MainModel"

@ComponentV2
export default struct CartItem{
  @Param @Require goods:ICartListItem
  @Event changeNum:(num:number,cartid:string)=>void
  @Event removeItem:(cartid:string)=>void;
  @Event checkedItem:(cartid:string,check:boolean)=>void;
    build(){
      Row(){
        Column(){
          Checkbox({ name: 'cartItem', group: 'checkboxGroup' })
            .select(this.goods.flag)
            .selectedColor(0x0000FF)
            .shape(CheckBoxShape.CIRCLE)
            .onChange((value: boolean) => {
                this.checkedItem(this.goods.cartid,value);
            }).margin({left:10,right:10})
        }
        Column(){
          Image(this.goods.img1).width(80).height(140)
        }
        Column(){
          Text(this.goods.proname)
            .maxLines(2)
            .fontSize(12)
            .width("50%")
            .textOverflow({overflow:TextOverflow.Ellipsis})
          Text("￥"+this.goods.originprice).fontColor("#ff9999").fontWeight(600).margin({top:10})
          Row(){
            Button("-",{type:ButtonType.Circle}).backgroundColor("#FF9999").width(16).onClick(()=>{
              if(this.goods.num===1) return;
              this.changeNum(this.goods.num-1,this.goods.cartid)
            })
            Text(this.goods.num.toString()).fontSize(18).margin({left:10,right:10})
            Button("+",{type:ButtonType.Circle}).backgroundColor("#FF9999").width(16).onClick(()=>{
              this.changeNum(this.goods.num+1,this.goods.cartid)
            })
          }
        }.alignItems(HorizontalAlign.Start)
        .margin({left:20})
        Column(){
          Image($r("app.media.remove")).width(20).onClick(()=>{
            this.removeItem(this.goods.cartid)
          }).margin({left:10})
        }
      }.backgroundColor("#FFF")
      .width("100%")
      .padding(10)
    }
}
