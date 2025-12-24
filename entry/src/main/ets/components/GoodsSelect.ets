@ComponentV2
export default struct GoodsSelect{
  @Param @Require title:string;
  @BuilderParam context:()=>void;
    build(){
      Flex({direction:FlexDirection.Row,justifyContent:FlexAlign.Start}){
        Column(){
          Text(this.title)
        }.width("15%")
        Column(){
          this.context()
        }.width("83%").margin({left:10})
      }.margin({top:5})


    }
}
