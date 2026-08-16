#!/bin/bash

echo "🚀 Iniciando instalación automatizada de tu Bot de WhatsApp..."

# 1. Actualizar sistema e instalar herramientas base
apt-get update -y
apt-get install -y curl wget git build-essential at
systemctl enable --now atd

# 2. Instalar Node.js v18 (Versión estable requerida)
curl -fsSL https://nodesource.com | bash -
apt-get install -y nodejs

# 3. Instalar Chromium y dependencias para Puppeteer
apt-get install -y chromium-browser --no-install-recommends

# 4. Instalar PM2 de forma global
npm install -g pm2

# 5. Crear directorio del proyecto
rm -rf /root/mi-nuevo-bot
mkdir -p /root/mi-nuevo-bot
cd /root/mi-nuevo-bot

# 6. Inicializar proyecto e instalar dependencias corregidas
npm init -y
npm install github:wwebjs/whatsapp-web.js#main qrcode-terminal dotenv mercadopago express

# 7. Crear el archivo de configuración .env inicial
echo "MP_ACCESS_TOKEN=TU_TOKEN_DE_MERCADO_PAGO_AQUI" > .env

# 8. Escribir el código fuente definitivo index.js
cat << 'EOF' > index.js
require('dotenv').config();
const { Client, LocalAuth, MessageMedia } = require('whatsapp-web.js');
const qrcode = require('qrcode-terminal');
const { exec } = require('child_process');
const { MercadoPagoConfig, Preference } = require('mercadopago');
const express = require('express');

const app = express();
app.use(express.json());

const mpClient = new MercadoPagoConfig({ 
    accessToken: process.env.MP_ACCESS_TOKEN 
});

const client = new Client({
    authStrategy: new LocalAuth({
        clientId: "mi-sesion-vps"
    }),
    puppeteer: {
        headless: true,
        args: [
            '--no-sandbox', 
            '--disable-setuid-sandbox', 
            '--disable-dev-shm-usage', 
            '--disable-gpu', 
            '--no-first-run', 
            '--disable-extensions'
        ],
        timeout: 120000
    },
    authTimeoutMs: 120000
});

const t_users = {};

client.on('qr', (qr) => qrcode.generate(qr, { small: true }));
client.on('ready', () => console.log('¡Tu nuevo Bot Avanzado está conectado y operativo!'));

client.on('message', async (msg) => {
    const from = msg.from;
    const text = msg.body.trim();
    const command = text.toLowerCase();

    if (t_users[from] && t_users[from].step) {
        if (t_users[from].step === 'esperando_usuario') {
            if (!/^[a-zA-Z0-9]+$/.test(text)) {
                return await msg.reply('❌ El usuario solo debe contener letras y números. Intenta de nuevo:');
            }
            t_users[from].ssh_user = text;
            t_users[from].step = 'esperando_clave';
            return await msg.reply('🔑 Perfecto. Ahora escribe la *Contraseña* que deseas para tu cuenta SSH:');
        }

        if (t_users[from].step === 'esperando_clave') {
            if (!/^[a-zA-Z0-9]+$/.test(text)) {
                return await msg.reply('❌ La contraseña solo debe contener letras y números. Intenta de nuevo:');
            }
            t_users[from].ssh_pass = text;
            t_users[from].step = 'pagando';

            try {
                await msg.reply('⏳ Vinculando tus datos con Mercado Pago y generando tu link de acceso único...');
                const preference = new Preference(mpClient);
                const response = await preference.create({
                    body: {
                        items: [{
                            title: 'Suscripción Premium SSH - AUTOMÁTICA',
                            quantity: 1,
                            unit_price: 1500,
                            currency_id: 'ARS'
                        }],
                        external_reference: `${from}___${t_users[from].ssh_user}___${t_users[from].ssh_pass}`
                    }
                });

                await msg.reply(
                    `💳 *DATOS REGISTRADOS - PROCEDE AL PAGO*\n\n` +
                    `Tu cuenta se creará automáticamente apenas completes el pago aquí:\n` +
                    `${response.init_point}\n\n` +
                    `🚀 _Al completarse el sistema te enviará tus credenciales de forma nativa por aquí._`
                );
            } catch (error) {
                console.error(error);
                delete t_users[from];
                await msg.reply('⚠️ Error técnico al conectar con Mercado Pago. Flujo cancelado.');
            }
            return;
        }
    }

    if (command === 'menú' || command === 'menu' || command === 'hola' || command === '1' || command === '2' || command === '3' || command === '4') {
        if (command === '1') {
            try {
                await msg.reply('⏳ Buscando y preparando el archivo APK...');
                const media = MessageMedia.fromFilePath('./aplicacion.apk'); 
                await client.sendMessage(from, media, { caption: '📱 Aquí tienes nuestra aplicación oficial directamente desde el VPS.' });
            } catch (error) {
                await msg.reply('❌ Error: Recuerda subir tu archivo con el nombre "aplicacion.apk" dentro de la carpeta /root/mi-nuevo-bot/');
            }
            return;
        }

        if (command === '2') {
            const usuarioPrueba = 'tmp' + Math.floor(1000 + Math.random() * 9000);
            const clavePrueba = Math.floor(1000 + Math.random() * 9000).toString();
            const comandoLinux = `useradd -M -s /bin/false ${usuarioPrueba} && echo "${usuarioPrueba}:${clavePrueba}" | chpasswd && echo "userdel -f ${usuarioPrueba}" | at now + 2 hours`;

            exec(comandoLinux, (error) => {
                if (error) return msg.reply('❌ El sistema de pruebas está saturado.');
                msg.reply(`✨ *¡Tu Cuenta de Prueba Gratis ha sido creada!*\n\n⏱️ *Duración:* 2 horas exactas.\n👤 *Usuario:* ${usuarioPrueba}\n🔑 *Contraseña:* ${clavePrueba}`);
            });
            return;
        }

        if (command === '3') {
            t_users[from] = { step: 'esperando_usuario' };
            await msg.reply('👤 Por favor, escribe el nombre de *Usuario* (letras y números) que deseas registrar para tu cuenta Premium:');
            return;
        }

        if (command === '4') {
            await msg.reply(`🔄 *RENOVACIÓN DE SERVICIO*\n\nEscribe tu nombre de *Usuario* actual y adjunta tu comprobante.`);
            return;
        }

        await msg.reply(
            '⚡ *MENÚ PRINCIPAL - SELECCA UNA OPCIÓN* ⚡\n\n' +
            'Responde digitando únicamente el número:\n\n' +
            '1️⃣ *Descargar Aplicación*\n' +
            '2️⃣ *Prueba Gratis*\n' +
            '3️⃣ *Comprar*\n' +
            '4️⃣ *Renovar*\n\n' +
            '━━━━━━━━━━━━━━━━━━━━━━━━'
        );
    }
});

app.post('/webhook-mp', async (req, res) => {
    res.sendStatus(200);
    const { action, data } = req.body;
    if (action === "payment.created" || action === "payment.updated" || req.query.type === "payment") {
        const paymentId = data ? data.id : req.query['data.id'];
        if (!paymentId) return;

        try {
            const response = await fetch(`https://mercadopago.com{paymentId}`, {
                headers: { 'Authorization': `Bearer ${process.env.MP_ACCESS_TOKEN}` }
            });
            const paymentData = await response.json();

            if (paymentData.status === 'approved') {
                const extRef = paymentData.external_reference;
                if (extRef && extRef.includes('___')) {
                    const [whatsappId, sshUser, sshPass] = extRef.split('___');
                    const comandoLinux = `useradd -M -s /bin/false ${sshUser} && echo "${sshUser}:${sshPass}" | chpasswd && echo "userdel -f ${sshUser}" | at now + 30 days`;
                    
                    exec(comandoLinux, async (error) => {
                        if (error) {
                            await client.sendMessage(whatsappId, `❌ Error al crear tu usuario automático. ID de pago: ${paymentId}`);
                        } else {
                            await client.sendMessage(whatsappId, `✅ *¡PAGO APROBADO Y CUENTA ACTIVADA!*\n\n👤 *Usuario:* ${sshUser}\n🔑 *Contraseña:* ${sshPass}\n⏱️ *Duración:* 30 días.`);
                        }
                    });
                }
            }
        } catch (e) {
            console.error(e);
        }
    }
});

app.listen(8080, () => console.log('Servidor HTTP escuchando pagos en puerto 8080'));
client.initialize();
EOF

echo "✅ Instalación completada."
echo "👉 Para arrancar el bot y escanear el QR, ejecuta: cd /root/mi-nuevo-bot && node index.js"
