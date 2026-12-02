import json
import os


def save_to_json(file_name: str, folder_path: str, value: dict | list) -> None:
    """Saves dictionary/list to json file.

    Args:
        file_name (str): name of created json file.
        folder_path (str): folder when file_name will be saved.
        value (dict | list): this object will be saved.

    """
    os.makedirs(folder_path, exist_ok=True)
    with open(f"{folder_path}\\{file_name}", "w", encoding="utf-8") as file:
        json.dump(value, file, ensure_ascii=False, indent=4)
