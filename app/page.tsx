import Link from "next/link";
const features=[
 ["রক্তদাতা খুঁজুন","রক্তের গ্রুপ, জেলা ও উপজেলা অনুযায়ী দাতা খোঁজার ব্যবস্থা।","/donors"],
 ["রক্তের আবেদন","প্রয়োজনীয় তথ্য দিয়ে রক্তের আবেদন জমা দিন।","/request-blood"],
 ["রিকোয়েস্ট বোর্ড","প্রকাশিত আবেদনগুলোর অবস্থা দেখুন।","/request-board"],
 ["জেলা ও উপজেলা","নিজ এলাকার শাখা, কার্যক্রম ও পরিসংখ্যান দেখুন।","/branches"],
 ["সদস্য র‍্যাংকিং","যাচাইকৃত অবদানের ভিত্তিতে র‍্যাংকিং।","/ranking"],
 ["সদস্য ড্যাশবোর্ড","প্রোফাইল, কার্যক্রম ও আবেদন পরিচালনা।","/member"]
];
export default function HomePage(){return <main>
 <section className="hero"><div className="container hero-grid"><div><span className="eyebrow">মানবতার বন্ধনে একসাথে</span>
 <h1>এক ফোঁটা রক্ত,<br/><span style={{color:"var(--red)"}}>বাঁচাতে পারে একটি জীবন।</span></h1>
 <p className="lead">LIFE BLOOD NETWORK স্বেচ্ছায় রক্তদাতা ও রক্তের প্রয়োজন থাকা মানুষের মধ্যে দায়িত্বশীল সংযোগ গড়ে তোলার একটি উদ্যোগ।</p>
 <div style={{display:"flex",gap:12,flexWrap:"wrap",marginTop:24}}><Link className="btn" href="/donors">রক্তদাতা খুঁজুন</Link><Link className="btn btn-outline" href="/register">সদস্য হিসেবে যোগ দিন</Link></div></div>
 <div className="hero-card"><div className="drop">♥</div><h2 style={{textAlign:"center"}}>রক্তদানের মাধ্যমে পাশে দাঁড়ান</h2><p className="muted" style={{textAlign:"center"}}>দাতার সম্মতি, নিরাপত্তা এবং তথ্যের গোপনীয়তা আমাদের অগ্রাধিকার।</p></div></div></section>
 <section className="section"><div className="container"><div className="section-head"><div><span className="eyebrow">আমাদের সেবা</span><h2>একটি প্ল্যাটফর্মে প্রয়োজনীয় সেবা</h2><p className="muted">প্রতিটি বিভাগের জন্য আলাদা পেজ ও নিজস্ব কনটেন্ট তৈরি করা হবে।</p></div></div>
 <div className="grid">{features.map(([title,desc,href])=><article className="card" key={href}><h3>{title}</h3><p className="muted">{desc}</p><Link href={href} style={{color:"var(--red)",fontWeight:700}}>বিস্তারিত দেখুন →</Link></article>)}</div></div></section>
 </main>}