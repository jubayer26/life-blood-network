import Link from "next/link";

const features = [
  { icon: "🩸", title: "রক্তদাতা খুঁজুন", desc: "রক্তের গ্রুপ, জেলা ও উপজেলা অনুযায়ী দাতা খুঁজুন।", href: "/donors" },
  { icon: "📋", title: "রক্তের আবেদন", desc: "রক্তের প্রয়োজন জানিয়ে আবেদন জমা দিন।", href: "/request-blood" },
  { icon: "🤝", title: "আবেদন বোর্ড", desc: "চলমান ও যাচাইকৃত রক্তের আবেদন দেখুন।", href: "/request-board" },
  { icon: "📍", title: "জেলা ও উপজেলা", desc: "নিজ এলাকার শাখা ও কার্যক্রম খুঁজে নিন।", href: "/branches" },
  { icon: "🏅", title: "সদস্য র‍্যাংকিং", desc: "যাচাইকৃত অবদানের ভিত্তিতে স্বীকৃতি।", href: "/ranking" },
  { icon: "👤", title: "সদস্য পোর্টাল", desc: "প্রোফাইল ও নিজের কার্যক্রম পরিচালনা।", href: "/member" },
];

const bloodGroups = ["A+", "A-", "B+", "B-", "AB+", "AB-", "O+", "O-"];

export default function HomePage() {
  return (
    <main>
      <section className="hero">
        <div className="container hero-grid">
          <div className="hero-copy">
            <span className="eyebrow"><span className="eyebrow-dot" /> মানবতার বন্ধনে একসাথে</span>
            <h1>এক ফোঁটা রক্ত,<br /><span>বাঁচাতে পারে একটি জীবন।</span></h1>
            <p className="lead">রক্তের প্রয়োজনে সঠিক মানুষের সঙ্গে যোগাযোগের একটি দায়িত্বশীল উদ্যোগ। স্বেচ্ছায় রক্তদাতা হোন, মানুষের পাশে দাঁড়ান।</p>
            <div className="hero-actions">
              <Link className="btn" href="/donors">রক্তদাতা খুঁজুন <span aria-hidden="true">→</span></Link>
              <Link className="btn btn-outline" href="/register">ডোনার হিসেবে যোগ দিন</Link>
            </div>
            <div className="hero-note"><span>✓</span> স্বেচ্ছাসেবী উদ্যোগ <span>✓</span> তথ্যের গোপনীয়তা <span>✓</span> মানবিক সংযোগ</div>
          </div>
          <div className="hero-visual" aria-label="রক্তদানের বার্তা">
            <div className="visual-orbit orbit-one" /><div className="visual-orbit orbit-two" />
            <div className="visual-heart">♥</div>
            <div className="visual-tag tag-top"><span>●</span> Donate with care</div>
            <div className="visual-tag tag-bottom"><strong>একসাথে</strong><small>জীবনের আশায়</small></div>
          </div>
        </div>
      </section>

      <section className="quick-search">
        <div className="container search-panel">
          <div><span className="eyebrow">দ্রুত খুঁজুন</span><h2>আপনার প্রয়োজনীয় রক্তদাতা খুঁজুন</h2><p className="muted">রক্তের গ্রুপ নির্বাচন করে অনুসন্ধান শুরু করুন।</p></div>
          <div className="blood-group-list">{bloodGroups.map(group => <Link href={`/donors?bloodGroup=${encodeURIComponent(group)}`} key={group}>{group}</Link>)}</div>
        </div>
      </section>

      <section className="section">
        <div className="container">
          <div className="section-head"><div><span className="eyebrow">আমাদের সেবা</span><h2>মানবিক সংযোগ, এক প্ল্যাটফর্মে</h2><p className="muted">রক্তদাতা, স্বেচ্ছাসেবক ও রক্তের প্রয়োজন থাকা মানুষের জন্য পরিকল্পিত সেবা।</p></div><Link className="text-link" href="/about">আমাদের সম্পর্কে →</Link></div>
          <div className="feature-grid">{features.map(item => <article className="feature-card" key={item.href}><div className="feature-icon" aria-hidden="true">{item.icon}</div><h3>{item.title}</h3><p>{item.desc}</p><Link href={item.href}>বিস্তারিত দেখুন <span aria-hidden="true">→</span></Link></article>)}</div>
        </div>
      </section>

      <section className="join-section"><div className="container join-panel"><div><span className="eyebrow">আজই যুক্ত হোন</span><h2>আপনার ছোট্ট উদ্যোগ<br />কারও জীবনে বড় আশা হতে পারে।</h2><p>রক্তদাতা হিসেবে নিবন্ধন করুন অথবা স্বেচ্ছাসেবী হিসেবে আমাদের উদ্যোগে যুক্ত হোন।</p></div><div className="join-actions"><Link className="btn btn-light" href="/register">সদস্য হোন</Link><Link className="btn btn-ghost" href="/request-blood">রক্তের আবেদন করুন</Link></div></div></section>
    </main>
  );
}
