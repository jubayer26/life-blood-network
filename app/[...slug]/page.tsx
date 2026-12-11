import Link from "next/link";
import {notFound} from "next/navigation";
const pages:Record<string,{title:string;intro:string;details:string[]}>={
 about:{title:"আমাদের সম্পর্কে",intro:"LIFE BLOOD NETWORK-এর লক্ষ্য স্বেচ্ছায় রক্তদাতাদের দায়িত্বশীল নেটওয়ার্ক গড়ে তোলা।",details:["স্বেচ্ছাসেবী ও দাতাদের সংযোগ","জেলা ও উপজেলা ভিত্তিক শাখা","তথ্য যাচাই ও গোপনীয়তার নীতি"]},
 donors:{title:"রক্তদাতা খুঁজুন",intro:"রক্তের গ্রুপ এবং এলাকা নির্বাচন করে উপযুক্ত দাতা খোঁজার ব্যবস্থা।",details:["রক্তের গ্রুপ অনুযায়ী অনুসন্ধান","জেলা ও উপজেলা ফিল্টার","শুধু যাচাইকৃত ও সম্মতিদানকারী দাতার তথ্য"]},
 register:{title:"সদস্য নিবন্ধন",intro:"নতুন সদস্য হওয়ার আবেদন জমা দেওয়ার পেজ।",details:["মোবাইল OTP যাচাই","এলাকা ও শাখা নির্বাচন","আবেদনের অবস্থা দেখা"]},
 "request-blood":{title:"রক্তের আবেদন",intro:"রক্তের প্রয়োজন হলে আবেদন জমা দিন। জরুরি চিকিৎসায় হাসপাতালের সঙ্গে যোগাযোগ করুন।",details:["রক্তের গ্রুপ ও প্রয়োজনীয় পরিমাণ","হাসপাতাল ও প্রয়োজনের সময়","ব্যক্তিগত যোগাযোগের তথ্য সুরক্ষিত রাখা"]},
 "request-board":{title:"রক্তের আবেদন বোর্ড",intro:"প্রকাশিত রক্তের আবেদন এবং প্রতিটির বর্তমান অবস্থা এখানে দেখা যাবে।",details:["Open, Accepted, In Progress, Completed অবস্থা","একটি আবেদনে একজন দায়িত্বপ্রাপ্ত গ্রহণকারী","সম্পন্ন হওয়ার পর যাচাই"]},
 ranking:{title:"জাতীয় ও স্থানীয় র‍্যাংকিং",intro:"যাচাইকৃত সম্পন্ন অবদান ও সেবার মানের ভিত্তিতে র‍্যাংকিং।",details:["জাতীয় জেলা ও উপজেলা র‍্যাংকিং","প্রতিটি জেলার অভ্যন্তরীণ উপজেলা তালিকা","সেরা দাতা ও স্বেচ্ছাসেবক"]},
 branches:{title:"জেলা ও উপজেলা শাখা",intro:"বাংলাদেশের জেলা ও উপজেলা অনুযায়ী শাখার আলাদা পেজ থাকবে।",details:["জেলা ভিত্তিক শাখা","প্রতিটি উপজেলার নিজস্ব পেজ","শাখার দায়িত্বপ্রাপ্ত ও কার্যক্রম"]},
 contact:{title:"যোগাযোগ",intro:"প্ল্যাটফর্ম পরিচালনা ও সহায়তার যোগাযোগের তথ্য।",details:["সাধারণ সহায়তা","শাখা সংক্রান্ত যোগাযোগ","অভিযোগ ও তথ্য সংশোধন"]},
 member:{title:"সদস্য ড্যাশবোর্ড",intro:"সদস্যরা নিজেদের প্রোফাইল, কার্যক্রম, অর্জন এবং আবেদন পরিচালনা করবেন।",details:["প্রোফাইল ও কার্যক্রমের ইতিহাস","স্টার ও অর্জন","আইডি কার্ড ও টি-শার্ট আবেদন"]},
 "id-card":{title:"আইডি কার্ড আবেদন",intro:"নির্ধারিত ফি ও যাচাই প্রক্রিয়া অনুসরণ করে আইডি কার্ডের আবেদন।",details:["আবেদন ও পেমেন্ট যাচাই","অ্যাডমিন অনুমোদন","ব্যাচ ও বিতরণের অবস্থা"]},
 "t-shirt":{title:"টি-শার্ট আবেদন",intro:"সদস্যরা সাইজ নির্বাচন করে টি-শার্টের আবেদন জমা দিতে পারবেন।",details:["সাইজ নির্বাচন","পেমেন্ট ও অনুমোদন","ব্যাচভিত্তিক বিতরণ"]}
};
export default async function SectionPage({params}:{params:Promise<{slug:string[]}>}) {
 const {slug}=await params;const page=pages[slug.join("/")];if(!page)notFound();
 return <main><section className="page-hero"><div className="container"><span className="eyebrow">LIFE BLOOD NETWORK</span><h1>{page.title}</h1><p className="lead">{page.intro}</p></div></section>
 <section className="section"><div className="container"><div className="card"><h2>এই বিভাগের বৈশিষ্ট্য</h2><ul style={{lineHeight:2.2,color:"var(--muted)"}}>{page.details.map(x=><li key={x}>{x}</li>)}</ul><p className="muted">এটি প্রাথমিক পেজ কাঠামো। পরবর্তী ধাপে ফর্ম, ডেটাবেস ও অনুমতি-নিয়ন্ত্রিত কার্যক্রম যুক্ত হবে।</p><Link className="btn btn-outline" href="/">হোমে ফিরে যান</Link></div></div></section></main>;
}