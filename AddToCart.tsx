"use client";
export default function AddToCart({product}:{product:any}){
 function add(){const cart=JSON.parse(localStorage.getItem("dtodo-cart")||"[]");const found=cart.find((x:any)=>x.id===product.id);if(found)found.qty+=1;else cart.push({...product,qty:1});localStorage.setItem("dtodo-cart",JSON.stringify(cart));window.dispatchEvent(new Event("cart-updated"));alert("Producto agregado al carrito.");}
 return <button className="btn" onClick={add}>Agregar al carrito</button>;
}
