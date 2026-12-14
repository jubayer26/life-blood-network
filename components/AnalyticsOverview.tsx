"use client";
type Metric = { label: string; value: number | string; hint: string; tone?: "cyan" | "violet" | "pink" | "green" };
type Bar = { label: string; value: number };
export default function AnalyticsOverview({title,subtitle,metrics,chartTitle,bars,sideTitle,sideItems}:{title:string;subtitle:string;metrics:Metric[];chartTitle:string;bars:Bar[];sideTitle:string;sideItems:string[]}){
 const max=Math.max(1,...bars.map(x=>x.value));
 return <section className="analytics-dashboard">
  <div className="analytics-topline"><div><span className="analytics-kicker">LIFE BLOOD NETWORK / ANALYTICS</span><h2>{title}</h2><p>{subtitle}</p></div><span className="analytics-live"><i/> LIVE DATA</span></div>
  <div className="analytics-metrics">{metrics.map((m,i)=><article className={`analytics-metric ${m.tone||["cyan","violet","pink","green"][i%4]}`} key={m.label}><div className="analytics-metric-head"><span>{m.label}</span><b>{["◈","↗","♥","✦"][i%4]}</b></div><strong>{m.value}</strong><small>{m.hint}</small><div className="analytics-spark"><i style={{width:`${Math.min(100,Math.max(8,Number(m.value)||8))}%`}}/></div></article>)}</div>
  <div className="analytics-lower"><article className="analytics-panel analytics-chart"><div className="analytics-panel-head"><div><span>PERFORMANCE</span><h3>{chartTitle}</h3></div><span className="analytics-period">বর্তমান ডেটা</span></div>{bars.length?<div className="analytics-bars">{bars.map(b=><div className="analytics-bar-col" key={b.label}><strong>{b.value}</strong><div className="analytics-bar-track"><i style={{height:`${Math.max(5,b.value/max*100)}%`}}/></div><small>{b.label}</small></div>)}</div>:<div className="analytics-empty">এখনো পর্যাপ্ত ডেটা নেই। নতুন রেকর্ড যুক্ত হলে এখানে চার্ট দেখা যাবে।</div>}</article>
   <article className="analytics-panel analytics-side"><div className="analytics-panel-head"><div><span>QUICK INSIGHTS</span><h3>{sideTitle}</h3></div><b>•••</b></div>{sideItems.length?<ul>{sideItems.map((item,i)=><li key={item}><span className="analytics-bullet">{String(i+1).padStart(2,"0")}</span>{item}</li>)}</ul>:<div className="analytics-empty">এখনো কোনো তথ্য পাওয়া যায়নি।</div>}</article></div>
 </section>;
}
