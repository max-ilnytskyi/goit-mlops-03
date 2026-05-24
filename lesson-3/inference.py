import argparse
from pathlib import Path

import torch
from PIL import Image
from torchvision.models import MobileNet_V2_Weights


MODEL_PATH = "model.pt"


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Run image classification with a TorchScript model."
    )
    parser.add_argument("image_path", type=str, help="Path to the input image.")
    parser.add_argument(
        "--model-path",
        type=str,
        default=MODEL_PATH,
        help="Path to the TorchScript model.",
    )
    return parser.parse_args()


def load_image(image_path: str) -> Image.Image:
    path = Path(image_path)

    if not path.exists():
        raise FileNotFoundError(f"Image file not found: {image_path}")

    return Image.open(path).convert("RGB")


def predict(
    model: torch.jit.ScriptModule, image: Image.Image
) -> list[tuple[str, float]]:
    weights = MobileNet_V2_Weights.DEFAULT
    preprocess = weights.transforms()
    categories = weights.meta["categories"]

    input_tensor = preprocess(image).unsqueeze(0)

    with torch.no_grad():
        output = model(input_tensor)
        probabilities = torch.nn.functional.softmax(output[0], dim=0)
        top_probabilities, top_indices = torch.topk(probabilities, 3)

    results = []

    for probability, index in zip(top_probabilities, top_indices):
        class_name = categories[index.item()]
        confidence = probability.item()
        results.append((class_name, confidence))

    return results


def main() -> None:
    args = parse_args()

    model_path = Path(args.model_path)

    if not model_path.exists():
        raise FileNotFoundError(f"Model file not found: {args.model_path}")

    model = torch.jit.load(str(model_path))
    model.eval()

    image = load_image(args.image_path)
    predictions = predict(model, image)

    print("Top-3 predictions:")

    for rank, (class_name, confidence) in enumerate(predictions, start=1):
        print(f"{rank}. {class_name}: {confidence:.4f}")


if __name__ == "__main__":
    main()
