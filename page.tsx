"use client";
import {useEffect,useMemo,useState} from "react";
import {supabase} from "@/lib/supabase";
import {money} from "@/lib/money";

const cats=["Todo","Mujer","Hombre","Hogar","Ofertas","Otros"];
const demo=[
 {id:"d1",name:"Vestido Beige",price:120,description:"Tallas S · M · L",category:"Mujer",image_url:"https://images.unsplash.com/photo-1595777457583-95e059d581b8?w=600",badge:"NUEVO"},
 {id:"d2",name:"Jean Azul",price:150,description:"Tallas 28 a 34",category:"Mujer",image_url:"https://images.unsplash.com/photo-1542272604-787c3835535d?w=600",badge:"TOP"},
 {id:"d3",name:"Polo Hombre",price:85,description:"Tallas S · M · L · XL",category:"Hombre",image_url:"https://images.unsplash.com/photo-1586790170083-2f9ceadc732d?w=600",badge:""},
 {id:"d4",name:"Blusa de temporada",price:70,description:"Tallas M · L",category:"Ofertas",image_url:"https://images.unsplash.com/photo-1554568218-0f1715e72254?w=600",badge:"OFERTA"}
];
type Product={id:string;name:string;price:number;description?:string;category?:string;image_url?:string|null;badge?:string;stock?:number};
export default function Home(){
 const [products,setProducts]=useState<Product[]>(demo);const [cat,setCat]=useState("Todo");const [query,setQuery]=useState("");const [cart,setCart]=useState<Product[]>([]);const [showCart,setShowCart]=useState(false);const [customer,setCustomer]=useState({name:"",address:"",note:""});
 useEffect(()=>{const load=async()=>{if(!supabase)return;const{data,error}=await supabase.from("products").select("id,name,price,description,image_url,stock,active,category,badge").eq("active",true).gt("stock",0).order("created_at",{ascending:false});if(!error&&data?.length)setProducts(data.map((p:any)=>({...p,category:p.category||"Otros"})));};load();try{setCart(JSON.parse(localStorage.getItem("dtodo-cart")||"[]"))}catch{}},[]);
 useEffect(()=>{localStorage.setItem("dtodo-cart",JSON.stringify(cart));window.dispatchEvent(new Event("cart-updated"))},[cart]);
 const filtered=useMemo(()=>products.filter(p=>(cat==="Todo"||p.category===cat||cat==="Ofertas"&&p.badge?.toLowerCase().includes("oferta"))&&(`${p.name} ${p.description||""}`).toLowerCase().includes(query.toLowerCase())),[products,cat,query]);
 const total=cart.reduce((s,p)=>s+Number(p.price),0);
 function add(p:Product){setCart([...cart,p]);}
 function remove(i:number){setCart(cart.filter((_,idx)=>idx!==i))}
 function sendWhatsApp(){if(!cart.length)return alert("Tu carrito está vacío.");if(!customer.name.trim()||!customer.address.trim())return alert("Completá tu nombre y tu barrio/dirección.");const lines=cart.map(p=>`• ${p.name} - ${money(p.price)}`).join("%0A");const msg=`Hola, D'Todo Santa Cruz. Soy ${encodeURIComponent(customer.name)}.%0AQuiero realizar este pedido:%0A${lines}%0A%0ATotal de productos: ${encodeURIComponent(money(total))}%0AEntrega: ${encodeURIComponent(customer.address)}%0AIndicaciones: ${encodeURIComponent(customer.note||"Sin indicaciones")}`;const phone=process.env.NEXT_PUBLIC_WHATSAPP_NUMBER||"59161500650";window.open(`https://wa.me/${phone}?text=${msg}`,"_blank");}
 return <main className="container">
 <section className="hero"><img src="https://images.unsplash.com/photo-1483985988355-763728e1935b?w=1200" alt="Colección de moda"/><div className="hero-copy"><h1>Todo lo que buscas,<br/><em>en un solo lugar.</em></h1><p>Ropa, hogar, accesorios y mucho más. Encontrá tus favoritos y pedí fácilmente por WhatsApp.</p><a className="btn gold" href="#productos">Ver productos</a></div></section>
 <div className="search">🔎 <input value={query} onChange={e=>setQuery(e.target.value)} placeholder="Buscar ropa, hogar, ofertas..."/></div>
 <section id="categorias"><div className="filters">{cats.map(c=><button key={c} className={cat===c?"active":""} onClick={()=>setCat(c)}>{c}</button>)}</div></section>
 <section className="section" id="productos"><h2 className="section-title">Productos <span>destacados ✨</span></h2>{filtered.length?<div className="products">{filtered.map(p=><article className="product" key={p.id}>{p.badge&&<span className="badge">{p.badge}</span>}{p.image_url?<img className="product-image" src={p.image_url} alt={p.name}/>:<div className="product-image placeholder">Foto próximamente</div>}<div className="product-body"><h3>{p.name}</h3><p>{p.description||p.category||"Disponible"}</p><div className="price">{money(p.price)}</div><button className="btn-card" onClick={()=>add(p)}>Agregar +</button></div></article>)}</div>:<div className="empty">No encontramos productos con esa búsqueda.</div>}</section>
 <section className="story"><h2>De todo, para ti.</h2><p>Variedad · Calidad · Estilo. Comprá desde Santa Cruz y coordiná tu entrega por WhatsApp. Envíos a consultar según destino.</p><p>📱 WhatsApp: 61500650</p></section>
 <footer className="footer">© {new Date().getFullYear()} D'Todo Santa Cruz · VARIEDAD · CALIDAD · ESTILO</footer>
 {cart.length>0&&<div className="cartbar"><span>🛍️ <b>{cart.length}</b> · <b>{money(total)}</b></span><button onClick={()=>setShowCart(true)}>Ver carrito</button></div>}
 {showCart&&<div className="modal" onClick={()=>setShowCart(false)}><div className="modal-card" onClick={e=>e.stopPropagation()}><h2 style={{fontFamily:"Playfair Display"}}>Tu pedido</h2>{cart.map((p,i)=><div className="item" key={`${p.id}-${i}`}><span>{p.name}<br/><b>{money(p.price)}</b></span><button className="remove" onClick={()=>remove(i)}>Quitar</button></div>)}<p style={{padding:"14px 0"}}><b>Total: {money(total)}</b></p><div className="field"><label>Tu nombre</label><input value={customer.name} onChange={e=>setCustomer({...customer,name:e.target.value})} placeholder="Nombre y apellido"/></div><div className="field"><label>Tu barrio / dirección</label><input value={customer.address} onChange={e=>setCustomer({...customer,address:e.target.value})} placeholder="Zona, barrio y referencia"/></div><div className="field"><label>Indicaciones (opcional)</label><textarea value={customer.note} onChange={e=>setCustomer({...customer,note:e.target.value})} placeholder="Talla, color o detalles del pedido"/></div><button className="btn whatsapp" style={{width:"100%"}} onClick={sendWhatsApp}>Enviar pedido por WhatsApp</button><button className="btn" style={{width:"100%",marginTop:8}} onClick={()=>setShowCart(false)}>Seguir comprando</button></div></div>}
 </main>
}
