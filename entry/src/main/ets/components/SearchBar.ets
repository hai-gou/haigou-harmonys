@ComponentV2
export default struct SearchBar{
  @Local searchText:string=""
    build(){
      Stack({alignContent:Alignment.Start}){
        TextInput({placeholder:"请输入您要搜索的关键字",text:this.searchText}).onChange((value:string)=>{
          this.searchText=value;
        }).width("80%")
          .padding({left:40})
        Image($r("app.media.searchIcon")).width(20)
          .margin({left:10,right:10})
      }.margin({top:10})
    }
}