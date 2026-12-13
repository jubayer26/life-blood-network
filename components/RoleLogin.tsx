"use client";
import Link from "next/link";
import {useState,type FormEvent} from "react";
import {useRouter} from "next/navigation";
import {createSupabaseClient} from "../lib/supabase";

const ROOT_EMAIL = "cyberhexo426@gmail.com";

function readableError(value: unknown): string {
 if (typeof value === "string") return value;
 if (value && typeof value === "object") {
  const e = value as {message?:unknown;error_description?:unknown;code?:unknown;details?:unknown;hint?:unknown};
  const message = typeof e.message === "string" ? e.message : typeof e.error_description === "string" ? e.error_description : "";
  const code = typeof e.code === "string" ? e.code : "";
  const details = typeof e.details === "string" ? e.details : "";
  const hint = typeof e.hint === "string" ? e.hint : "";
  return [message, code ? `[${code}]` : "", details, hint].filter(Boolean).join(" · ") || "অজানা সমস্যা হয়েছে।";
 }
 return "অজানা সমস্যা হয়েছে।";
}

export default function RoleLogin({portal}:{portal:"admin"|"super-admin"}){
 const [email,setEmail]=useState(portal==="super-admin"?ROOT_EMAIL:"");
 const [password,setPassword]=useState("");
 const [busy,setBusy]=useState(false);
 const [error,setError]=useState("");
 const router=useRouter();
 const isRoot=portal==="super-admin";
 const title=isRoot?"Super Admin":"Admin";

 async function login(e:FormEvent){
  e.preventDefault();setBusy(true);setError("");
  try{
   const normalizedEmail=email.trim().toLowerCase();
   if(isRoot&&normalizedEmail!==ROOT_EMAIL)throw new Error("এই ইমেইলটি Super Admin Login-এর জন্য নির্ধারিত।");
   const s=createSupabaseClient();
   const {data,error}=await s.auth.signInWithPassword({email:normalizedEmail,password});
   if(error)throw error;
   if(!data.user)throw new Error("Login সম্পন্ন হয়নি।");
   const {data:p,error:pe}=await s.from("profiles").select("role").eq("id",data.user.id).single();
   if(pe)throw pe;
   const allowed=isRoot
    ? p.role==="super_admin"&&data.user.email?.toLowerCase()===ROOT_EMAIL
    : ["admin","moderator","super_admin","district_admin","upazila_admin"].includes(p.role);
   if(!allowed){
    await s.auth.signOut();
    throw new Error(isRoot?"এই অ্যাকাউন্ট Super Admin হিসেবে অনুমোদিত নয়।":"এই অ্যাকাউন্টের Admin অনুমতি নেই।");
   }
   router.replace(isRoot?"/super-admin":"/admin");router.refresh();
  }catch(x){setError(readableError(x));}
  finally{setBusy(false);}
 }

 return <main className="auth-page"><section className="auth-card"><div className="auth-mark">♥</div><span className="eyebrow">LIFE BLOOD NETWORK · SECURE ACCESS</span><h1>{title} Login</h1><p className="muted">{isRoot?"নির্ধারিত Super Admin ইমেইল ও পাসওয়ার্ড দিয়ে প্রবেশ করুন।":"অনুমোদিত কেন্দ্রীয় Admin, Moderator এবং শাখা Admin-দের জন্য।"}</p><form onSubmit={login}><label htmlFor="admin-email">ইমেইল ঠিকানা</label><input id="admin-email" className="form-control" type="email" required autoComplete="username" placeholder="admin@example.com" value={email} readOnly={isRoot} onChange={e=>setEmail(e.target.value)}/><label htmlFor="admin-password">পাসওয়ার্ড</label><input id="admin-password" className="form-control" type="password" required minLength={8} autoComplete="current-password" placeholder="আপনার পাসওয়ার্ড" value={password} onChange={e=>setPassword(e.target.value)}/><button className="btn auth-submit" type="submit" disabled={busy}>{busy?"অপেক্ষা করুন...":isRoot?"Super Admin Login":"Admin Login"}</button></form>{error&&<div className="inline-error">{error}</div>}<Link className="back-link" href="/">← মূল ওয়েবসাইটে ফিরে যান</Link></section></main>;
}
