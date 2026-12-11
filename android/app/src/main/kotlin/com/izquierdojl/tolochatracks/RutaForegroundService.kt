package com.izquierdojl.tolochatracks

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager
import androidx.core.app.NotificationCompat

class RutaForegroundService : Service() {
    companion object {
        const val CANAL_ID = "grabacion_ruta"
        const val NOTIFICACION_ID = 4201
        const val ACCION_INICIAR = "com.izquierdojl.tolochatracks.ruta.INICIAR"
        const val ACCION_ACTUALIZAR = "com.izquierdojl.tolochatracks.ruta.ACTUALIZAR"
        const val ACCION_PAUSAR = "com.izquierdojl.tolochatracks.ruta.PAUSAR"
        const val ACCION_REANUDAR = "com.izquierdojl.tolochatracks.ruta.REANUDAR"
        const val ACCION_DETENER = "com.izquierdojl.tolochatracks.ruta.DETENER"
        const val EXTRA_ESTADO = "estado"
        const val ESTADO_GRABANDO = "grabando"
        const val ESTADO_PAUSA_MANUAL = "pausaManual"
        const val ESTADO_PAUSA_AUTOMATICA_INMOVILIDAD = "pausaAutomaticaInmovilidad"
        const val ESTADO_PAUSA_AUTOMATICA_VELOCIDAD = "pausaAutomaticaVelocidad"
        const val ESTADO_AVISO_INMOVILIDAD = "avisoInmovilidad"
        const val ESTADO_AVISO_VELOCIDAD = "avisoVelocidadImposible"
    }

    private var estado = ESTADO_GRABANDO
    private val pausado: Boolean
        get() = estado == ESTADO_PAUSA_MANUAL ||
            estado == ESTADO_PAUSA_AUTOMATICA_INMOVILIDAD ||
            estado == ESTADO_PAUSA_AUTOMATICA_VELOCIDAD
    private var guardando = false
    private var wakeLock: PowerManager.WakeLock? = null

    override fun onCreate() {
        super.onCreate()
        crearCanal()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACCION_INICIAR -> {
                estado = ESTADO_GRABANDO
                guardando = false
                iniciarPrimerPlano()
                actualizarWakeLock()
            }
            ACCION_ACTUALIZAR -> {
                estado = intent.getStringExtra(EXTRA_ESTADO) ?: ESTADO_GRABANDO
                guardando = false
                actualizarNotificacion()
                actualizarWakeLock()
            }
            ACCION_PAUSAR -> {
                estado = ESTADO_PAUSA_MANUAL
                actualizarNotificacion()
                actualizarWakeLock()
                enviarAccion("pausar")
            }
            ACCION_REANUDAR -> {
                estado = ESTADO_GRABANDO
                actualizarNotificacion()
                actualizarWakeLock()
                enviarAccion("reanudar")
            }
            ACCION_DETENER -> {
                guardando = true
                actualizarNotificacion("Guardando la ruta…")
                liberarWakeLock()
                enviarAccion("detener")
            }
            else -> iniciarPrimerPlano()
        }
        return START_NOT_STICKY
    }

    override fun onBind(intent: Intent?): IBinder? = null

    private fun iniciarPrimerPlano() {
        val notificacion = construirNotificacion()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            startForeground(
                NOTIFICACION_ID,
                notificacion,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_LOCATION,
            )
        } else {
            startForeground(NOTIFICACION_ID, notificacion)
        }
    }

    private fun actualizarNotificacion(texto: String? = null) {
        val gestor = getSystemService(NotificationManager::class.java)
        gestor.notify(NOTIFICACION_ID, construirNotificacion(texto))
    }

    private fun construirNotificacion(texto: String? = null): Notification {
        val abrirApp = PendingIntent.getActivity(
            this,
            0,
            Intent(this, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
            },
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val titulo = when {
            guardando -> "TolochaTracks · Guardando"
            estado == ESTADO_PAUSA_MANUAL -> "TolochaTracks · En pausa"
            estado == ESTADO_PAUSA_AUTOMATICA_INMOVILIDAD ||
                estado == ESTADO_PAUSA_AUTOMATICA_VELOCIDAD ->
                "TolochaTracks · Pausa automática"
            else -> "TolochaTracks · Grabando"
        }
        val cuerpo = texto ?: when (estado) {
            ESTADO_PAUSA_MANUAL ->
                "La ruta está en pausa. Toca Reanudar para continuar."
            ESTADO_PAUSA_AUTOMATICA_INMOVILIDAD ->
                "Sin movimiento: se reanudará sola al moverte."
            ESTADO_PAUSA_AUTOMATICA_VELOCIDAD ->
                "Velocidad imposible para esta actividad: en pausa."
            ESTADO_AVISO_INMOVILIDAD ->
                "Sin movimiento hace un rato, pero la grabación sigue."
            ESTADO_AVISO_VELOCIDAD ->
                "Velocidad imposible para esta actividad, pero la grabación sigue."
            else ->
                if (guardando) {
                    "Guardando la ruta en el dispositivo"
                } else {
                    "Registrando tu ruta en segundo plano"
                }
        }
        val builder = NotificationCompat.Builder(this, CANAL_ID)
            .setSmallIcon(R.drawable.ic_stat_tolochatracks)
            .setContentTitle(titulo)
            .setContentText(cuerpo)
            .setContentIntent(abrirApp)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setShowWhen(false)
            .setCategory(NotificationCompat.CATEGORY_SERVICE)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)

        if (!guardando) {
            if (pausado) {
                builder.addAction(
                    R.drawable.ic_stat_play,
                    "Reanudar",
                    accion(ACCION_REANUDAR, 2),
                )
            } else {
                builder.addAction(
                    R.drawable.ic_stat_pause,
                    "Pausar",
                    accion(ACCION_PAUSAR, 1),
                )
            }
            builder.addAction(
                R.drawable.ic_stat_stop,
                "Finalizar",
                accion(ACCION_DETENER, 3),
            )
        }
        return builder.build()
    }

    private fun accion(accion: String, codigo: Int): PendingIntent = PendingIntent.getService(
        this,
        codigo,
        Intent(this, RutaForegroundService::class.java).setAction(accion),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )

    private fun enviarAccion(accion: String) {
        Handler(Looper.getMainLooper()).post {
            CanalRuta.canal?.invokeMethod("accion", accion)
        }
    }

    private fun adquirirWakeLock() {
        if (wakeLock?.isHeld == true) return
        wakeLock = getSystemService(PowerManager::class.java)
            .newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "TolochaTracks:grabacion")
            .apply {
                setReferenceCounted(false)
                acquire(12 * 60 * 60 * 1000L)
            }
    }

    private fun actualizarWakeLock() {
        if (pausado) {
            liberarWakeLock()
        } else {
            adquirirWakeLock()
        }
    }

    private fun liberarWakeLock() {
        wakeLock?.let { if (it.isHeld) it.release() }
        wakeLock = null
    }

    private fun crearCanal() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val canal = NotificationChannel(
            CANAL_ID,
            "Grabación de rutas",
            NotificationManager.IMPORTANCE_LOW,
        ).apply {
            description = "Notificación del servicio de grabación GPS"
            setShowBadge(false)
        }
        getSystemService(NotificationManager::class.java).createNotificationChannel(canal)
    }

    override fun onDestroy() {
        liberarWakeLock()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            stopForeground(STOP_FOREGROUND_REMOVE)
        } else {
            @Suppress("DEPRECATION")
            stopForeground(true)
        }
        super.onDestroy()
    }
}
