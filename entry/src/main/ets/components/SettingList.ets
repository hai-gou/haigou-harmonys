import { OrderList, SettingItem } from "../model/SettingModel"

@ComponentV2
export default struct SettingList{
   @Param @Require list:OrderList;
    build(){
      Grid(){
        ForEach(this.list,(item:SettingItem)=>{
            GridItem(){
              Column(){
                Image($r(item.icon)).width(40)
                Text(item.name)
              }.height("100%")
              .justifyContent(FlexAlign.Center)
              .onClick(()=>{
                if(item.eventHandler) item.eventHandler(item)
              })
            }.height("100%")
        })
      }.width("90%")
      .height(80)
      .backgroundColor("white")
      .borderRadius(20)
      .margin({top:10,bottom:10})
      .columnsTemplate("1fr 1fr 1fr 1fr")
      .columnsGap(5)

    }
}