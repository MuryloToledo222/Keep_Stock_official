import json
import os
import ssl
import uuid

try:
    import paho.mqtt.client as mqtt
except Exception:
    mqtt = None


def iniciar_mqtt(ao_receber_leitura):
    # Recebe as leituras que o ESP32 publica no broker (main.py do dispositivo)
    broker = os.getenv("MQTT_BROKER", "")
    if not broker:
        print("MQTT desativado: informe o MQTT_BROKER no arquivo .env.")
        return None
    if mqtt is None:
        print("MQTT desativado: paho-mqtt não instalado. Instale com: pip install paho-mqtt")
        return None

    topico = os.getenv("MQTT_TOPICO", "sensores/leitura")

    def ao_conectar(cliente, dados, flags, codigo, propriedades=None):
        print(f"MQTT conectado ao broker ({codigo}). Ouvindo o tópico {topico}")
        cliente.subscribe(topico)

    def ao_receber(cliente, dados, mensagem):
        try:
            ao_receber_leitura(json.loads(mensagem.payload))
        except Exception as e:
            print(f"Aviso: mensagem MQTT ignorada: {e}")

    cliente = mqtt.Client(mqtt.CallbackAPIVersion.VERSION2, client_id=f"keepstock-{uuid.uuid4().hex[:8]}")
    cliente.username_pw_set(os.getenv("MQTT_USUARIO", ""), os.getenv("MQTT_SENHA", ""))
    if os.getenv("MQTT_PORTA", "8883") == "8883":
        cliente.tls_set_context(ssl.create_default_context())
    cliente.on_connect = ao_conectar
    cliente.on_message = ao_receber

    # connect_async + loop_start reconectam sozinhos se a internet cair
    cliente.connect_async(broker, int(os.getenv("MQTT_PORTA", "8883")), keepalive=60)
    cliente.loop_start()
    return cliente
