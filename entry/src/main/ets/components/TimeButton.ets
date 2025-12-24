import { AxiosResponse } from "@ohos/axios";
import  api from "../api/api";
interface  ITel{
  tel:string;
}
@ComponentV2
export default struct TimeButton{
  @Param @Require tel:string;
  @Param maxTime:number=5;
  @Local time:number=0;
  @Param  authCode:string="";
  @Event $authCode:(value:string)=>void=(value:string)=>{};
    build(){
        Column(){
          Button("获取验证码"+(this.time===0 ? "" : "("+this.time+"秒)")).onClick(()=>{
            this.setTimeHandler();
            api.post("/api/user/dosendmsgcode",{tel:this.tel} as ITel).then((res:AxiosResponse)=>{
              this.$authCode(String(res.data.data))
            })
          }).enabled(this.time===0)
        }
    }
    public  setTimeHandler(){
      if(this.time===0){
        this.time=this.maxTime;
      }
     let id=setInterval(()=>{
          this.time--;
          if(this.time===0){
            clearInterval(id);
          }
      },1000);
    }
}