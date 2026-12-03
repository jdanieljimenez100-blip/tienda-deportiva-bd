# =====================================================
#  Deportes en Juego - Programa de la tienda deportiva
#  Proyecto de Base de Datos
#
#  Hecho con Python + Tkinter (ventanas) + MySQL
#  Para correrlo:  python tienda.py
#  Antes hay que crear el archivo config.ini (ver README.md)
# =====================================================

import os
import configparser
import datetime
import tkinter as tk
from tkinter import ttk, messagebox

import mysql.connector

conexion = None     # conexion a MySQL
principal = None    # ventana principal


# =====================================================
#  FUNCIONES PARA USAR LA BASE DE DATOS
# =====================================================

def conectar():
    """Lee config.ini y se conecta con el usuario de la aplicacion"""
    global conexion

    carpeta = os.path.dirname(os.path.abspath(__file__))
    archivo = os.path.join(carpeta, "config.ini")

    if not os.path.exists(archivo):
        messagebox.showerror("Falta config.ini",
                             "No encontré el archivo config.ini.\n\n"
                             "Copia config_ejemplo.ini, ponle de nombre config.ini "
                             "y escribe ahí la clave del usuario app_tienda.")
        return False

    config = configparser.ConfigParser()
    config.read(archivo, encoding="utf-8")

    try:
        usuario = config.get("mysql", "usuario")

        # el programa NO debe entrar con una cuenta administradora
        if usuario.lower() in ("root", "admin_tienda"):
            messagebox.showerror("Usuario no permitido",
                                 "El programa no se conecta con " + usuario + ".\n"
                                 "Usa el usuario app_tienda en config.ini")
            return False

        conexion = mysql.connector.connect(
            host=config.get("mysql", "host"),
            port=config.getint("mysql", "puerto"),
            user=usuario,
            password=config.get("mysql", "clave"),
            database=config.get("mysql", "base"),
            autocommit=True
        )
        return True
    except (mysql.connector.Error, configparser.Error, ValueError) as e:
        messagebox.showerror("Error de conexión", "No me pude conectar a MySQL:\n\n" + str(e))
        return False


def consultar(sql, parametros=()):
    """Hace un SELECT y regresa la lista de filas.
    Los valores van en 'parametros' (con %s), nunca pegados al texto del SQL."""
    try:
        cursor = conexion.cursor()
        cursor.execute(sql, parametros)
        filas = cursor.fetchall()
        cursor.close()
        return filas
    except mysql.connector.Error as e:
        messagebox.showerror("Error", "No se pudo hacer la consulta:\n\n" + str(e.msg))
        return []


def llamar(procedimiento, parametros=()):
    """Llama a un procedimiento almacenado.
    Si sale bien regresa los parametros (sirve para leer los OUT).
    Si sale mal muestra el mensaje de la base de datos y regresa None."""
    try:
        cursor = conexion.cursor()
        resultado = cursor.callproc(procedimiento, parametros)
        cursor.close()
        return resultado
    except mysql.connector.Error as e:
        messagebox.showerror("No se pudo", str(e.msg))
        return None


# =====================================================
#  FUNCIONES DE AYUDA PARA LAS VENTANAS
# =====================================================

def nueva_ventana(titulo):
    v = tk.Toplevel(principal)
    v.title(titulo)
    tk.Label(v, text=titulo, font=("Arial", 14, "bold")).pack(pady=(10, 5))
    return v


def campo(marco, texto, fila, ancho=30):
    """Pone una etiqueta y una caja de texto en una fila"""
    tk.Label(marco, text=texto).grid(row=fila, column=0, sticky="e", padx=5, pady=3)
    caja = tk.Entry(marco, width=ancho)
    caja.grid(row=fila, column=1, sticky="w", padx=5, pady=3)
    return caja


def poner_texto(caja, texto):
    caja.delete(0, "end")
    caja.insert(0, texto)


def crear_tabla(ventana, columnas, alto=10, ancho_columna=95):
    """Crea una tabla (Treeview) con barra para bajar"""
    marco = tk.Frame(ventana)
    marco.pack(fill="both", expand=True, padx=10, pady=5)

    tabla = ttk.Treeview(marco, columns=columnas, show="headings", height=alto)
    for col in columnas:
        tabla.heading(col, text=col)
        tabla.column(col, width=ancho_columna)

    barra = ttk.Scrollbar(marco, orient="vertical", command=tabla.yview)
    tabla.configure(yscrollcommand=barra.set)
    tabla.pack(side="left", fill="both", expand=True)
    barra.pack(side="right", fill="y")
    return tabla


def llenar_tabla(tabla, filas):
    tabla.delete(*tabla.get_children())
    for fila in filas:
        valores = []
        for dato in fila:
            if dato is None:
                valores.append("")
            else:
                valores.append(dato)
        tabla.insert("", "end", values=valores)


def fila_seleccionada(tabla, avisar=True):
    seleccion = tabla.selection()
    if not seleccion:
        if avisar:
            messagebox.showwarning("Aviso", "Primero selecciona un renglón de la tabla")
        return None
    return tabla.item(seleccion[0], "values")


def id_del_combo(combo):
    """Los combos tienen textos tipo '5 - Futbol', regresa el 5"""
    texto = combo.get()
    if texto == "":
        return None
    return int(texto.split(" - ")[0])


def elegir_en_combo(combo, nombre):
    """Busca en el combo el texto que termina con ese nombre y lo selecciona"""
    for opcion in combo["values"]:
        if opcion.split(" - ", 1)[1] == nombre:
            combo.set(opcion)
            return
    combo.set("")


def leer_entero(texto, nombre_campo):
    try:
        return int(texto)
    except ValueError:
        messagebox.showwarning("Dato incorrecto", nombre_campo + " debe ser un número entero")
        return None


def leer_precio(texto, nombre_campo, puede_ir_vacio=False):
    """Regresa el numero, o None si esta vacio. Regresa 'error' si no es numero."""
    texto = texto.strip()
    if texto == "" and puede_ir_vacio:
        return None
    try:
        return float(texto)
    except ValueError:
        messagebox.showwarning("Dato incorrecto", nombre_campo + " debe ser un número (ejemplo: 350.50)")
        return "error"


def hoy():
    return datetime.date.today().isoformat()


def hace_dias(n):
    return (datetime.date.today() - datetime.timedelta(days=n)).isoformat()


def fecha_valida(texto):
    try:
        datetime.date.fromisoformat(texto)
        return True
    except ValueError:
        messagebox.showwarning("Fecha incorrecta", "Escribe la fecha así: AAAA-MM-DD\nEjemplo: " + hoy())
        return False


def lista_variantes():
    """Textos para el combo de variantes que se pueden vender o recibir"""
    filas = consultar("SELECT id_variante, articulo, talla, color, precio, existencia "
                      "FROM vw_existencias WHERE disponible = 'Si' "
                      "ORDER BY articulo, talla, color")
    textos = []
    for f in filas:
        textos.append(f"{f[0]} - {f[1]} | {f[2]} | {f[3]} | ${f[4]} | hay {f[5]}")
    return textos


# =====================================================
#  1. CATEGORIAS
# =====================================================

def ventana_categorias():
    v = nueva_ventana("Categorías")

    formulario = tk.Frame(v)
    formulario.pack(pady=5)
    caja_nombre = campo(formulario, "Nombre:", 0)
    activa = tk.IntVar(value=1)
    tk.Checkbutton(formulario, text="Activa", variable=activa).grid(row=1, column=1, sticky="w")

    botones = tk.Frame(v)
    botones.pack(pady=5)

    tabla = crear_tabla(v, ("ID", "Nombre", "Activa"), ancho_columna=140)

    def cargar():
        filas = consultar("SELECT id_categoria, nombre, IF(activo = 1, 'Si', 'No') "
                          "FROM categorias ORDER BY nombre")
        llenar_tabla(tabla, filas)

    def limpiar():
        caja_nombre.delete(0, "end")
        activa.set(1)
        tabla.selection_remove(tabla.selection())

    def agregar():
        if llamar("sp_agregar_categoria", (caja_nombre.get(),)) is not None:
            messagebox.showinfo("Listo", "Categoría guardada", parent=v)
            limpiar()
            cargar()

    def modificar():
        fila = fila_seleccionada(tabla)
        if fila is None:
            return
        if llamar("sp_editar_categoria", (int(fila[0]), caja_nombre.get(), activa.get())) is not None:
            messagebox.showinfo("Listo", "Categoría modificada", parent=v)
            limpiar()
            cargar()

    def al_seleccionar(evento):
        fila = fila_seleccionada(tabla, avisar=False)
        if fila is not None:
            poner_texto(caja_nombre, fila[1])
            activa.set(1 if fila[2] == "Si" else 0)

    tk.Button(botones, text="Agregar", width=12, command=agregar).pack(side="left", padx=3)
    tk.Button(botones, text="Guardar cambios", width=14, command=modificar).pack(side="left", padx=3)
    tk.Button(botones, text="Limpiar", width=10, command=limpiar).pack(side="left", padx=3)
    tk.Label(v, text="Para desactivar: selecciona, quita la palomita de 'Activa' y guarda cambios",
             fg="gray").pack()

    tabla.bind("<<TreeviewSelect>>", al_seleccionar)
    cargar()


# =====================================================
#  2. ARTICULOS
# =====================================================

def ventana_articulos():
    v = nueva_ventana("Artículos")

    # --- buscar ---
    marco_buscar = tk.Frame(v)
    marco_buscar.pack(pady=3)
    tk.Label(marco_buscar, text="Buscar (nombre, categoría o marca):").pack(side="left")
    caja_buscar = tk.Entry(marco_buscar, width=30)
    caja_buscar.pack(side="left", padx=5)

    # --- formulario ---
    formulario = tk.LabelFrame(v, text="Datos del artículo")
    formulario.pack(padx=10, pady=5)
    caja_nombre = campo(formulario, "Nombre:", 0, 40)
    caja_desc = campo(formulario, "Descripción:", 1, 40)
    tk.Label(formulario, text="Categoría:").grid(row=2, column=0, sticky="e", padx=5, pady=3)
    combo_cat = ttk.Combobox(formulario, state="readonly", width=37)
    combo_cat.grid(row=2, column=1, sticky="w", padx=5)
    caja_marca = campo(formulario, "Marca:", 3, 25)
    caja_precio = campo(formulario, "Precio:", 4, 12)
    activo = tk.IntVar(value=1)
    tk.Checkbutton(formulario, text="Activo", variable=activo).grid(row=5, column=1, sticky="w")

    botones = tk.Frame(v)
    botones.pack(pady=3)

    tabla = crear_tabla(v, ("ID", "Artículo", "Descripción", "Categoría", "Marca", "Precio", "Activo"))
    tabla.column("Artículo", width=170)
    tabla.column("Descripción", width=220)

    def cargar_categorias():
        filas = consultar("SELECT id_categoria, nombre FROM categorias ORDER BY nombre")
        combo_cat["values"] = [f"{f[0]} - {f[1]}" for f in filas]

    def cargar():
        patron = "%" + caja_buscar.get() + "%"
        filas = consultar("SELECT id_articulo, articulo, descripcion, categoria, marca, precio, activo "
                          "FROM vw_articulos "
                          "WHERE articulo LIKE %s OR categoria LIKE %s OR IFNULL(marca, '') LIKE %s "
                          "ORDER BY articulo",
                          (patron, patron, patron))
        llenar_tabla(tabla, filas)

    def limpiar():
        for caja in (caja_nombre, caja_desc, caja_marca, caja_precio):
            caja.delete(0, "end")
        combo_cat.set("")
        activo.set(1)
        tabla.selection_remove(tabla.selection())

    def datos_del_formulario():
        precio = leer_precio(caja_precio.get(), "El precio", puede_ir_vacio=True)
        if precio == "error":
            return None
        return (caja_nombre.get(), caja_desc.get(), id_del_combo(combo_cat), caja_marca.get(), precio)

    def agregar():
        datos = datos_del_formulario()
        if datos is None:
            return
        if llamar("sp_agregar_articulo", datos) is not None:
            messagebox.showinfo("Listo", "Artículo guardado.\nAhora agrégale sus variantes (talla y color).",
                                parent=v)
            limpiar()
            cargar()

    def modificar():
        fila = fila_seleccionada(tabla)
        if fila is None:
            return
        datos = datos_del_formulario()
        if datos is None:
            return
        if llamar("sp_editar_articulo", (int(fila[0]),) + datos + (activo.get(),)) is not None:
            messagebox.showinfo("Listo", "Artículo modificado", parent=v)
            limpiar()
            cargar()

    def al_seleccionar(evento):
        fila = fila_seleccionada(tabla, avisar=False)
        if fila is not None:
            poner_texto(caja_nombre, fila[1])
            poner_texto(caja_desc, fila[2])
            elegir_en_combo(combo_cat, fila[3])
            poner_texto(caja_marca, fila[4])
            poner_texto(caja_precio, fila[5])
            activo.set(1 if fila[6] == "Si" else 0)

    tk.Button(marco_buscar, text="Buscar", command=cargar).pack(side="left")
    tk.Button(botones, text="Agregar", width=12, command=agregar).pack(side="left", padx=3)
    tk.Button(botones, text="Guardar cambios", width=14, command=modificar).pack(side="left", padx=3)
    tk.Button(botones, text="Limpiar", width=10, command=limpiar).pack(side="left", padx=3)

    tabla.bind("<<TreeviewSelect>>", al_seleccionar)
    cargar_categorias()
    cargar()


# =====================================================
#  3. VARIANTES Y EXISTENCIAS
# =====================================================

def ventana_variantes():
    v = nueva_ventana("Variantes y existencias")

    # --- buscar ---
    marco_buscar = tk.Frame(v)
    marco_buscar.pack(pady=3)
    tk.Label(marco_buscar, text="Buscar (artículo, categoría, marca, talla o color):").pack(side="left")
    caja_buscar = tk.Entry(marco_buscar, width=25)
    caja_buscar.pack(side="left", padx=5)

    # --- formulario ---
    formulario = tk.LabelFrame(v, text="Datos de la variante")
    formulario.pack(padx=10, pady=5)
    tk.Label(formulario, text="Artículo:").grid(row=0, column=0, sticky="e", padx=5, pady=3)
    combo_art = ttk.Combobox(formulario, state="readonly", width=37)
    combo_art.grid(row=0, column=1, sticky="w", padx=5)
    caja_talla = campo(formulario, "Talla:", 1, 10)
    caja_color = campo(formulario, "Color:", 2, 15)
    caja_precio = campo(formulario, "Precio propio:", 3, 12)
    tk.Label(formulario, text="(vacío = usa el precio del artículo)", fg="gray").grid(row=3, column=2, sticky="w")
    tk.Label(formulario, text="(sin talla o color = 'Unica' / 'Sin color')", fg="gray").grid(row=1, column=2, sticky="w")
    activa = tk.IntVar(value=1)
    tk.Checkbutton(formulario, text="Activa", variable=activa).grid(row=4, column=1, sticky="w")

    botones = tk.Frame(v)
    botones.pack(pady=3)

    tabla = crear_tabla(v, ("ID", "Artículo", "Categoría", "Talla", "Color", "Precio",
                            "Precio propio", "Existencia", "Activa", "Disponible"), ancho_columna=85)
    tabla.column("Artículo", width=170)

    def cargar_articulos():
        filas = consultar("SELECT id_articulo, nombre FROM articulos ORDER BY nombre")
        combo_art["values"] = [f"{f[0]} - {f[1]}" for f in filas]

    def cargar():
        patron = "%" + caja_buscar.get() + "%"
        filas = consultar("SELECT id_variante, articulo, categoria, talla, color, precio, precio_propio, "
                          "existencia, activa, disponible "
                          "FROM vw_existencias "
                          "WHERE articulo LIKE %s OR categoria LIKE %s OR IFNULL(marca, '') LIKE %s "
                          "OR talla LIKE %s OR color LIKE %s "
                          "ORDER BY articulo, talla, color",
                          (patron, patron, patron, patron, patron))
        llenar_tabla(tabla, filas)

    def limpiar():
        for caja in (caja_talla, caja_color, caja_precio):
            caja.delete(0, "end")
        combo_art.set("")
        combo_art.config(state="readonly")
        activa.set(1)
        tabla.selection_remove(tabla.selection())

    def agregar():
        precio = leer_precio(caja_precio.get(), "El precio", puede_ir_vacio=True)
        if precio == "error":
            return
        datos = (id_del_combo(combo_art), caja_talla.get(), caja_color.get(), precio)
        if llamar("sp_agregar_variante", datos) is not None:
            messagebox.showinfo("Listo", "Variante guardada con existencia 0.\n"
                                         "Para subir la existencia registra una recepción de mercancía.",
                                parent=v)
            limpiar()
            cargar()

    def modificar():
        fila = fila_seleccionada(tabla)
        if fila is None:
            return
        precio = leer_precio(caja_precio.get(), "El precio", puede_ir_vacio=True)
        if precio == "error":
            return
        datos = (int(fila[0]), caja_talla.get(), caja_color.get(), precio, activa.get())
        if llamar("sp_editar_variante", datos) is not None:
            messagebox.showinfo("Listo", "Variante modificada", parent=v)
            limpiar()
            cargar()

    def al_seleccionar(evento):
        fila = fila_seleccionada(tabla, avisar=False)
        if fila is not None:
            elegir_en_combo(combo_art, fila[1])
            combo_art.config(state="disabled")   # el articulo de una variante no se cambia
            poner_texto(caja_talla, fila[3])
            poner_texto(caja_color, fila[4])
            poner_texto(caja_precio, fila[6])
            activa.set(1 if fila[8] == "Si" else 0)

    tk.Button(marco_buscar, text="Buscar", command=cargar).pack(side="left")
    tk.Button(botones, text="Agregar variante", width=15, command=agregar).pack(side="left", padx=3)
    tk.Button(botones, text="Guardar cambios", width=14, command=modificar).pack(side="left", padx=3)
    tk.Button(botones, text="Limpiar", width=10, command=limpiar).pack(side="left", padx=3)

    tabla.bind("<<TreeviewSelect>>", al_seleccionar)
    cargar_articulos()
    cargar()


# =====================================================
#  4. RECEPCION DE MERCANCIA
# =====================================================

def ventana_recepciones():
    v = nueva_ventana("Recepción de mercancía")

    formulario = tk.LabelFrame(v, text="Llegó mercancía")
    formulario.pack(padx=10, pady=5)
    tk.Label(formulario, text="Variante:").grid(row=0, column=0, sticky="e", padx=5, pady=3)
    combo_var = ttk.Combobox(formulario, state="readonly", width=65)
    combo_var.grid(row=0, column=1, sticky="w", padx=5)
    caja_cantidad = campo(formulario, "Cantidad recibida:", 1, 10)
    caja_nota = campo(formulario, "Nota (opcional):", 2, 40)

    botones = tk.Frame(v)
    botones.pack(pady=3)

    tk.Label(v, text="Historial de recepciones", font=("Arial", 10, "bold")).pack()
    tabla = crear_tabla(v, ("No.", "Fecha", "ID var.", "Artículo", "Talla", "Color", "Cantidad", "Nota"),
                        ancho_columna=80)
    tabla.column("Fecha", width=140)
    tabla.column("Artículo", width=170)

    def cargar():
        combo_var["values"] = lista_variantes()
        filas = consultar("SELECT id_recepcion, fecha, id_variante, articulo, talla, color, cantidad, nota "
                          "FROM vw_recepciones ORDER BY id_recepcion DESC")
        llenar_tabla(tabla, filas)

    def registrar():
        id_variante = id_del_combo(combo_var)
        if id_variante is None:
            messagebox.showwarning("Aviso", "Elige la variante que llegó", parent=v)
            return
        cantidad = leer_entero(caja_cantidad.get(), "La cantidad")
        if cantidad is None:
            return
        if llamar("sp_registrar_recepcion", (id_variante, cantidad, caja_nota.get())) is not None:
            existencia = consultar("SELECT existencia FROM vw_existencias WHERE id_variante = %s",
                                   (id_variante,))[0][0]
            messagebox.showinfo("Listo", f"Recepción registrada.\nExistencia actual: {existencia}", parent=v)
            combo_var.set("")
            caja_cantidad.delete(0, "end")
            caja_nota.delete(0, "end")
            cargar()

    tk.Button(botones, text="Registrar recepción", width=20, command=registrar).pack(side="left", padx=3)
    tk.Button(botones, text="Actualizar", width=12, command=cargar).pack(side="left", padx=3)
    cargar()


# =====================================================
#  5. VENTAS
# =====================================================

def ventana_ventas():
    v = nueva_ventana("Ventas")
    venta_actual = {"id": None}   # para recordar que venta esta seleccionada

    # --- buscar ---
    marco_buscar = tk.LabelFrame(v, text="Buscar ventas")
    marco_buscar.pack(fill="x", padx=10, pady=3)
    tk.Label(marco_buscar, text="No. venta:").pack(side="left", padx=(5, 0))
    caja_num = tk.Entry(marco_buscar, width=7)
    caja_num.pack(side="left", padx=5)
    tk.Label(marco_buscar, text="Fecha (AAAA-MM-DD):").pack(side="left")
    caja_fecha = tk.Entry(marco_buscar, width=12)
    caja_fecha.pack(side="left", padx=5)
    tk.Label(marco_buscar, text="Estado:").pack(side="left")
    combo_estado = ttk.Combobox(marco_buscar, values=["", "CAPTURA", "CONFIRMADA"], state="readonly", width=12)
    combo_estado.pack(side="left", padx=5)

    tabla_ventas = crear_tabla(v, ("No. venta", "Fecha", "Estado", "Cobro", "Total", "Método de pago"), alto=7,
                               ancho_columna=130)

    # --- detalle de la venta seleccionada ---
    marco_det = tk.LabelFrame(v, text="Detalle de la venta")
    marco_det.pack(fill="both", expand=True, padx=10, pady=5)

    etiqueta_venta = tk.Label(marco_det, text="Selecciona una venta o crea una nueva",
                              font=("Arial", 11, "bold"))
    etiqueta_venta.pack(pady=3)

    marco_agregar = tk.Frame(marco_det)
    marco_agregar.pack(pady=3)
    tk.Label(marco_agregar, text="Artículo:").pack(side="left")
    combo_var = ttk.Combobox(marco_agregar, state="readonly", width=60)
    combo_var.pack(side="left", padx=5)
    tk.Label(marco_agregar, text="Cantidad:").pack(side="left")
    caja_cantidad = tk.Entry(marco_agregar, width=6)
    caja_cantidad.pack(side="left", padx=5)

    marco_botones = tk.Frame(marco_det)
    marco_botones.pack(pady=3)

    tabla_det = crear_tabla(marco_det, ("ID var.", "Artículo", "Talla", "Color", "Cantidad", "Precio", "Importe"),
                            alto=6, ancho_columna=95)
    tabla_det.column("Artículo", width=200)

    etiqueta_total = tk.Label(marco_det, text="Total: $0.00", font=("Arial", 13, "bold"))
    etiqueta_total.pack(pady=3)

    def buscar():
        sql = "SELECT id_venta, fecha, estado, cobro, total, metodo FROM vw_ventas WHERE 1 = 1"
        parametros = []
        if caja_num.get().strip() != "":
            numero = leer_entero(caja_num.get(), "El número de venta")
            if numero is None:
                return
            sql += " AND id_venta = %s"
            parametros.append(numero)
        if caja_fecha.get().strip() != "":
            if not fecha_valida(caja_fecha.get().strip()):
                return
            sql += " AND DATE(fecha) = %s"
            parametros.append(caja_fecha.get().strip())
        if combo_estado.get() != "":
            sql += " AND estado = %s"
            parametros.append(combo_estado.get())
        sql += " ORDER BY id_venta DESC"
        llenar_tabla(tabla_ventas, consultar(sql, parametros))

    def ver_todas():
        caja_num.delete(0, "end")
        caja_fecha.delete(0, "end")
        combo_estado.set("")
        buscar()

    def cargar_detalle():
        combo_var["values"] = lista_variantes()
        id_venta = venta_actual["id"]
        if id_venta is None:
            return
        datos = consultar("SELECT estado, cobro, metodo FROM vw_ventas WHERE id_venta = %s", (id_venta,))
        if not datos:
            return
        estado, cobro, metodo = datos[0]
        texto = f"Venta No. {id_venta}   |   {estado}   |   {cobro}"
        if metodo:
            texto += f" ({metodo})"
        etiqueta_venta.config(text=texto)

        filas = consultar("SELECT id_variante, articulo, talla, color, cantidad, precio_unitario, importe "
                          "FROM vw_detalle_ventas WHERE id_venta = %s", (id_venta,))
        llenar_tabla(tabla_det, filas)

        total = consultar("SELECT fn_total_venta(%s)", (id_venta,))[0][0]
        etiqueta_total.config(text=f"Total: ${total}")

    def al_seleccionar_venta(evento):
        fila = fila_seleccionada(tabla_ventas, avisar=False)
        if fila is not None:
            venta_actual["id"] = int(fila[0])
            cargar_detalle()

    def hay_venta():
        if venta_actual["id"] is None:
            messagebox.showwarning("Aviso", "Primero selecciona una venta o crea una nueva", parent=v)
            return False
        return True

    def nueva():
        resultado = llamar("sp_nueva_venta", (0,))
        if resultado is not None:
            venta_actual["id"] = int(resultado[0])
            ver_todas()
            cargar_detalle()

    def agregar():
        if not hay_venta():
            return
        id_variante = id_del_combo(combo_var)
        if id_variante is None:
            messagebox.showwarning("Aviso", "Elige un artículo", parent=v)
            return
        cantidad = leer_entero(caja_cantidad.get(), "La cantidad")
        if cantidad is None:
            return
        if llamar("sp_agregar_a_venta", (venta_actual["id"], id_variante, cantidad)) is not None:
            combo_var.set("")
            caja_cantidad.delete(0, "end")
            buscar()
            cargar_detalle()

    def quitar():
        if not hay_venta():
            return
        fila = fila_seleccionada(tabla_det)
        if fila is None:
            return
        if llamar("sp_quitar_de_venta", (venta_actual["id"], int(fila[0]))) is not None:
            buscar()
            cargar_detalle()

    def confirmar():
        if not hay_venta():
            return
        total = consultar("SELECT fn_total_venta(%s)", (venta_actual["id"],))[0][0]
        pregunta = (f"¿Confirmar la venta No. {venta_actual['id']} por ${total}?\n\n"
                    "Después ya no se podrá cambiar.")
        if not messagebox.askyesno("Confirmar venta", pregunta, parent=v):
            return
        if llamar("sp_confirmar_venta", (venta_actual["id"],)) is not None:
            messagebox.showinfo("Listo", "Venta confirmada y existencias descontadas.\n"
                                         "Ahora registra el pago en la opción 'Pagos'.", parent=v)
            buscar()
            cargar_detalle()

    tk.Button(marco_buscar, text="Buscar", command=buscar).pack(side="left", padx=3)
    tk.Button(marco_buscar, text="Ver todas", command=ver_todas).pack(side="left", padx=3)
    tk.Button(marco_buscar, text="+ Nueva venta", bg="#d9ead3", command=nueva).pack(side="right", padx=5, pady=3)

    tk.Button(marco_botones, text="Agregar / cambiar cantidad", width=24, command=agregar).pack(side="left", padx=3)
    tk.Button(marco_botones, text="Quitar artículo", width=15, command=quitar).pack(side="left", padx=3)
    tk.Button(marco_botones, text="Confirmar venta", width=16, bg="#cfe2f3", command=confirmar).pack(side="left", padx=3)

    tabla_ventas.bind("<<TreeviewSelect>>", al_seleccionar_venta)
    ver_todas()
    combo_var["values"] = lista_variantes()


# =====================================================
#  6. PAGOS
# =====================================================

def ventana_pagos():
    v = nueva_ventana("Pagos")

    formulario = tk.LabelFrame(v, text="Registrar pago")
    formulario.pack(padx=10, pady=5)
    caja_venta = campo(formulario, "No. de venta:", 0, 10)
    etiqueta_info = tk.Label(formulario, text="", fg="blue")
    etiqueta_info.grid(row=1, column=0, columnspan=3, pady=3)
    caja_importe = campo(formulario, "Importe:", 2, 12)
    tk.Label(formulario, text="Método:").grid(row=3, column=0, sticky="e", padx=5, pady=3)
    combo_metodo = ttk.Combobox(formulario, values=["Efectivo", "Tarjeta", "Transferencia"],
                                state="readonly", width=15)
    combo_metodo.grid(row=3, column=1, sticky="w", padx=5)

    botones = tk.Frame(formulario)
    botones.grid(row=4, column=0, columnspan=3, pady=5)

    tk.Label(v, text="Ventas pendientes de cobro (da clic en una)", font=("Arial", 10, "bold")).pack()
    tabla_pend = crear_tabla(v, ("No. venta", "Fecha", "Total"), alto=5, ancho_columna=150)

    tk.Label(v, text="Ventas pagadas", font=("Arial", 10, "bold")).pack()
    tabla_pagadas = crear_tabla(v, ("No. venta", "Fecha del pago", "Importe", "Método"), alto=6,
                                ancho_columna=150)

    def cargar():
        llenar_tabla(tabla_pend, consultar("SELECT id_venta, fecha, total FROM vw_ventas "
                                           "WHERE cobro = 'Pendiente de cobro' ORDER BY id_venta"))
        llenar_tabla(tabla_pagadas, consultar("SELECT id_venta, fecha_pago, importe_pagado, metodo "
                                              "FROM vw_ventas WHERE cobro = 'Pagada' "
                                              "ORDER BY fecha_pago DESC"))

    def buscar_venta():
        numero = leer_entero(caja_venta.get(), "El número de venta")
        if numero is None:
            return
        datos = consultar("SELECT estado, cobro, total FROM vw_ventas WHERE id_venta = %s", (numero,))
        if not datos:
            etiqueta_info.config(text="Esa venta no existe")
            return
        estado, cobro, total = datos[0]
        etiqueta_info.config(text=f"Venta {numero}: {estado} - {cobro} - Total ${total}")
        poner_texto(caja_importe, total)

    def registrar():
        numero = leer_entero(caja_venta.get(), "El número de venta")
        if numero is None:
            return
        importe = leer_precio(caja_importe.get(), "El importe")
        if importe == "error":
            return
        if combo_metodo.get() == "":
            messagebox.showwarning("Aviso", "Elige el método de pago", parent=v)
            return
        if llamar("sp_registrar_pago", (numero, importe, combo_metodo.get())) is not None:
            messagebox.showinfo("Listo", f"Pago registrado. La venta {numero} quedó como PAGADA.", parent=v)
            caja_venta.delete(0, "end")
            caja_importe.delete(0, "end")
            combo_metodo.set("")
            etiqueta_info.config(text="")
            cargar()

    def al_seleccionar(evento):
        fila = fila_seleccionada(tabla_pend, avisar=False)
        if fila is not None:
            poner_texto(caja_venta, fila[0])
            buscar_venta()

    tk.Button(formulario, text="Buscar", command=buscar_venta).grid(row=0, column=2, padx=5)
    tk.Button(botones, text="Registrar pago", width=18, bg="#d9ead3", command=registrar).pack(side="left", padx=3)
    tk.Button(botones, text="Actualizar", width=12, command=cargar).pack(side="left", padx=3)

    tabla_pend.bind("<<TreeviewSelect>>", al_seleccionar)
    cargar()


# =====================================================
#  7. CONSULTAS E INFORMES
# =====================================================

def ventana_informes():
    v = nueva_ventana("Consultas e informes")
    pestanas = ttk.Notebook(v)
    pestanas.pack(fill="both", expand=True, padx=10, pady=5)

    # ---------- Ventas del dia ----------
    p1 = tk.Frame(pestanas)
    pestanas.add(p1, text="Ventas del día")
    arriba1 = tk.Frame(p1)
    arriba1.pack(pady=5)
    tk.Label(arriba1, text="Fecha (AAAA-MM-DD):").pack(side="left")
    caja_dia = tk.Entry(arriba1, width=12)
    caja_dia.insert(0, hoy())
    caja_dia.pack(side="left", padx=5)
    tabla1 = crear_tabla(p1, ("No. venta", "Fecha", "Estado", "Cobro", "Total", "Método"), ancho_columna=120)
    etiqueta1 = tk.Label(p1, text="", font=("Arial", 11, "bold"))
    etiqueta1.pack(pady=5)

    def ventas_del_dia():
        dia = caja_dia.get().strip()
        if not fecha_valida(dia):
            return
        filas = consultar("SELECT id_venta, fecha, estado, cobro, total, metodo FROM vw_ventas "
                          "WHERE DATE(fecha) = %s ORDER BY id_venta", (dia,))
        llenar_tabla(tabla1, filas)
        cobrado = consultar("SELECT fn_ingresos_periodo(%s, %s)", (dia, dia))[0][0]
        etiqueta1.config(text=f"{len(filas)} ventas   |   Cobrado ese día: ${cobrado}")

    tk.Button(arriba1, text="Consultar", command=ventas_del_dia).pack(side="left")

    # ---------- Ingresos ----------
    p2 = tk.Frame(pestanas)
    pestanas.add(p2, text="Ingresos por periodo")
    arriba2 = tk.Frame(p2)
    arriba2.pack(pady=5)
    tk.Label(arriba2, text="Desde:").pack(side="left")
    caja_desde2 = tk.Entry(arriba2, width=12)
    caja_desde2.insert(0, hace_dias(7))
    caja_desde2.pack(side="left", padx=5)
    tk.Label(arriba2, text="Hasta:").pack(side="left")
    caja_hasta2 = tk.Entry(arriba2, width=12)
    caja_hasta2.insert(0, hoy())
    caja_hasta2.pack(side="left", padx=5)
    tabla2 = crear_tabla(p2, ("Día", "Pagos recibidos", "Ingresos"), ancho_columna=180)
    etiqueta2 = tk.Label(p2, text="", font=("Arial", 12, "bold"))
    etiqueta2.pack(pady=5)

    def ingresos():
        desde = caja_desde2.get().strip()
        hasta = caja_hasta2.get().strip()
        if not fecha_valida(desde) or not fecha_valida(hasta):
            return
        filas = consultar("SELECT dia, num_pagos, ingresos FROM vw_ingresos_por_dia "
                          "WHERE dia BETWEEN %s AND %s ORDER BY dia", (desde, hasta))
        llenar_tabla(tabla2, filas)
        total = consultar("SELECT fn_ingresos_periodo(%s, %s)", (desde, hasta))[0][0]
        etiqueta2.config(text=f"Total de ingresos del periodo: ${total}")

    tk.Button(arriba2, text="Consultar", command=ingresos).pack(side="left")

    # ---------- Mas vendidos ----------
    p3 = tk.Frame(pestanas)
    pestanas.add(p3, text="Más vendidos")
    arriba3 = tk.Frame(p3)
    arriba3.pack(pady=5)
    tk.Label(arriba3, text="Desde:").pack(side="left")
    caja_desde3 = tk.Entry(arriba3, width=12)
    caja_desde3.insert(0, hace_dias(30))
    caja_desde3.pack(side="left", padx=5)
    tk.Label(arriba3, text="Hasta:").pack(side="left")
    caja_hasta3 = tk.Entry(arriba3, width=12)
    caja_hasta3.insert(0, hoy())
    caja_hasta3.pack(side="left", padx=5)
    tabla3 = crear_tabla(p3, ("Artículo", "Piezas vendidas", "Importe vendido"), ancho_columna=200)

    def mas_vendidos():
        desde = caja_desde3.get().strip()
        hasta = caja_hasta3.get().strip()
        if not fecha_valida(desde) or not fecha_valida(hasta):
            return
        filas = consultar("SELECT articulo, SUM(cantidad) AS piezas, SUM(importe) "
                          "FROM vw_articulos_vendidos WHERE fecha BETWEEN %s AND %s "
                          "GROUP BY articulo ORDER BY piezas DESC LIMIT 10", (desde, hasta))
        llenar_tabla(tabla3, filas)

    tk.Button(arriba3, text="Consultar", command=mas_vendidos).pack(side="left")

    # ---------- Existencias ----------
    p4 = tk.Frame(pestanas)
    pestanas.add(p4, text="Existencias por talla y color")
    tabla4 = crear_tabla(p4, ("Artículo", "Talla", "Color", "Precio", "Existencia", "Disponible"),
                         ancho_columna=110)
    tabla4.column("Artículo", width=200)

    def existencias():
        llenar_tabla(tabla4, consultar("SELECT articulo, talla, color, precio, existencia, disponible "
                                       "FROM vw_existencias ORDER BY articulo, talla, color"))

    tk.Button(p4, text="Actualizar", command=existencias).pack(pady=3)

    # ---------- Por reabastecer ----------
    p5 = tk.Frame(pestanas)
    pestanas.add(p5, text="Por reabastecer")
    tk.Label(p5, text="Variantes con 3 piezas o menos").pack(pady=5)
    tabla5 = crear_tabla(p5, ("ID var.", "Artículo", "Talla", "Color", "Existencia"), ancho_columna=120)
    tabla5.column("Artículo", width=220)

    def reabastecer():
        llenar_tabla(tabla5, consultar("SELECT id_variante, articulo, talla, color, existencia "
                                       "FROM vw_reabastecer ORDER BY existencia, articulo"))

    tk.Button(p5, text="Actualizar", command=reabastecer).pack(pady=3)

    # se cargan todas al abrir
    ventas_del_dia()
    ingresos()
    mas_vendidos()
    existencias()
    reabastecer()


# =====================================================
#  MENU PRINCIPAL
# =====================================================

def armar_menu():
    principal.title("Deportes en Juego")

    tk.Label(principal, text="Deportes en Juego", font=("Arial", 18, "bold")).pack(padx=40, pady=(20, 0))
    tk.Label(principal, text="Sistema de la tienda", font=("Arial", 11)).pack(pady=(0, 15))

    opciones = [
        ("1. Categorías", ventana_categorias),
        ("2. Artículos", ventana_articulos),
        ("3. Variantes y existencias", ventana_variantes),
        ("4. Recepción de mercancía", ventana_recepciones),
        ("5. Ventas", ventana_ventas),
        ("6. Pagos", ventana_pagos),
        ("7. Consultas e informes", ventana_informes),
    ]
    for texto, funcion in opciones:
        tk.Button(principal, text=texto, width=32, height=2, command=funcion).pack(padx=40, pady=3)

    tk.Button(principal, text="Salir", width=32, height=2, bg="#f4cccc",
              command=principal.destroy).pack(padx=40, pady=(12, 3))

    usuario = consultar("SELECT CURRENT_USER()")[0][0]
    tk.Label(principal, text="Conectado como: " + usuario, fg="gray").pack(side="bottom", pady=8)


def main():
    global principal
    principal = tk.Tk()
    if not conectar():
        principal.destroy()
        return
    armar_menu()
    principal.mainloop()
    conexion.close()


if __name__ == "__main__":
    main()
