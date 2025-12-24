export interface ICity{
  cityId:number;
  name:string;
  pinyin:string;
  isHot:number;
}
export  interface ICityList{
  letter:string;
  data:ICity[];
}
ObservedV2
export class IndexModel{
  @Track city:string;
  @Track userName:string;
  @Track token:string="";
  @Track userId:string="";
  constructor(city:string,userName:string) {
    this.city=city;
    this.userName=userName;
  }
}

export interface ISwiperItem{
  icon:string;
  name:string;
}

export interface IGoodsItem{
  banners: string[];
  proid: string,
  category: string,
  brand: string,
  proname: string,
  originprice: number,
  sales: number,
  stock: number,
  desc: string,
  issale: number,
  isrecommend: number,
  discount: number,
  isseckill: number,
  img1: string,
  img2: string,
  img3: string,
  img4: string
}

export interface IBrandItem{
  brand:string;
}