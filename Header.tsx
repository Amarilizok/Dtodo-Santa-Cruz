"use client";
import Image from "next/image";
import Link from "next/link";
import {useEffect,useState} from "react";
export default function Header(){
 const [count,setCount]=useState(0);
 useEffect(()=>{const read=()=>{try{const c=JSON.parse(localStorage.getItem("dtodo-cart")||"[]");setCount(c.reduce((n:number,x:any)=>n+x.qty,0))}catch{setCount(0)}};read();window.addEventListener("cart-updated",read);return()=>window.removeEventListener("cart-updated",read)},[]);
 return <header className="header"><div className="container"><div className="headrow"><Link href="/" className="brand"><Image src="/logo-dtodo.png" alt="D'Todo Santa Cruz" width={500} height={180} priority/></Link><div className="headlinks"><Link href="/login">Dueña</Link><a href="#productos">Productos</a></div></div><nav className="nav"><Link href="/">Inicio</Link><a href="/#categorias">Categorías</a><a href="/#productos">Catálogo</a><Link href="/admin">Administrar</Link></nav></div></header>;
}
