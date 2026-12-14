import numpy as np
import tensorflow as tf
import gradio as gr
from PIL import Image
from tensorflow.keras.applications.mobilenet_v2 import preprocess_input

IMG_SIZE = (224, 224)
MODEL_PATH = "wildfire_mobilenet.keras"

# The notebook's model contains a Lambda layer (MobileNetV2 preprocess_input).
# custom_objects tells Keras which function that name refers to. safe_mode=False
# is required to load Lambda layers and can run code stored in the model file,
# so only load a model file that you created yourself.
model = tf.keras.models.load_model(
    MODEL_PATH,
    custom_objects={"preprocess_input": preprocess_input},
    safe_mode=False,
)


def predict(pil_img):
    if pil_img is None:
        return "Upload an image first."
    img = pil_img.convert("RGB").resize(IMG_SIZE)
    batch = np.expand_dims(np.array(img), axis=0)
    prob = float(model.predict(batch, verbose=0)[0][0])
    label = "Wildfire" if prob >= 0.5 else "No Wildfire"
    return f"{label} (p = {prob:.3f})"


demo = gr.Interface(
    fn=predict,
    inputs=gr.Image(type="pil"),
    outputs="text",
    title="Wildfire Detection Demo",
    description="Upload a satellite image and the model predicts wildfire or no wildfire.",
)

if __name__ == "__main__":
    demo.launch(server_name="0.0.0.0", server_port=7860)
