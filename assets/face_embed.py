from deepface import DeepFace
import sys
import json

def get_embedding(image_path):
    try:
        result = DeepFace.represent(img_path=image_path, model_name="Facenet", enforce_detection=False)
        return result[0]["embedding"]
    except Exception as e:
        return {"error": str(e)}

if __name__ == "__main__":
    image_path = sys.argv[1]
    emb = get_embedding(image_path)
    print(json.dumps(emb))
