import torch
from torchvision.models import MobileNet_V2_Weights, mobilenet_v2


MODEL_OUTPUT_PATH = "model.pt"


def export_model() -> None:
    weights = MobileNet_V2_Weights.DEFAULT
    model = mobilenet_v2(weights=weights)
    model.eval()

    example_input = torch.rand(1, 3, 224, 224)

    traced_model = torch.jit.trace(model, example_input)
    traced_model.save(MODEL_OUTPUT_PATH)

    print(f"Model exported to {MODEL_OUTPUT_PATH}")


if __name__ == "__main__":
    export_model()