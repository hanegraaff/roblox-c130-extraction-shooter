# How the game code fits together

Start with the moment a Ground player picks up a launcher. That one action crosses the three code packages in this folder.

1. The [client](client/README.md) runs on the player's device. Its input controller notices the pickup button and sends the request.
2. The [server](server/README.md) runs the match for everyone. It checks who is asking, how far they are from the launcher and whether someone else has already claimed it. It creates the held launcher and shares the result.
3. Both sides can read the [shared modules](shared/README.md). These define common settings, valid inputs and reusable calculations. A player’s screen and the server can use the same definitions while the server owns the outcome.

The [reference image folders](images/) are inputs for the artists. Follow a reference to its Blender scene under [assets](../assets/README.md) to see how a concept becomes something players recognize. The [Rojo mapping](../default.project.json) shows the location of each code package in Studio.
