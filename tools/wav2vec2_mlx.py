"""The CTC model of build_aligned_timing.py on Apple's MLX, in full precision:
the same weights and the same arithmetic as transformers' Wav2Vec2ForCTC, at
more than twice its speed on Apple's GPU. Called like the torch model, it gives
an object with .logits.

  python tools/wav2vec2_mlx.py FILE.mp3     its output against torch's, 2 minutes of a file
"""
import sys

import mlx.core as mx
import numpy as np
import torch

import build_aligned_timing as al

STRIDES = [5, 2, 2, 2, 2, 2, 2]
LAYERS, HEADS, EPS = 24, 16, 1e-5


def gelu(x):
    return x * 0.5 * (1 + mx.erf(x * float(2 ** -.5)))


class Output:
    def __init__(self, logits):
        self.logits = logits


class Wav2Vec2:
    def __init__(self, folder):
        w = torch.load(folder / 'pytorch_model.bin', map_location='cpu', weights_only=True)
        g, v = (w[f'wav2vec2.encoder.pos_conv_embed.conv.weight_{x}'].float() for x in 'gv')
        self.position = mx.array((v * (g / v.norm(dim=(0, 1), keepdim=True))).numpy().transpose(0, 2, 1))
        # convolutions: torch's (out, in, width) is (out, width, in) here
        self.w = {k: mx.array(x.float().numpy().transpose(0, 2, 1) if k.endswith('conv.weight') else x.float().numpy())
                  for k, x in w.items() if 'conv.weight_' not in k and 'masked' not in k}
        mx.eval(self.position, self.w)
        self.forward = mx.compile(self.run)

    def norm(self, x, name):
        return mx.fast.layer_norm(x, self.w[name + '.weight'], self.w[name + '.bias'], EPS)

    def linear(self, x, name):
        return mx.addmm(self.w[name + '.bias'], x, self.w[name + '.weight'].T)

    def run(self, x):
        h = x[..., None]
        for i, stride in enumerate(STRIDES):
            p = f'wav2vec2.feature_extractor.conv_layers.{i}.'
            h = mx.conv1d(h, self.w[p + 'conv.weight'], stride=stride) + self.w[p + 'conv.bias']
            h = gelu(self.norm(h, p + 'layer_norm'))
        p = 'wav2vec2.feature_projection.'
        h = self.linear(self.norm(h, p + 'layer_norm'), p + 'projection')
        place = mx.conv1d(h, self.position, padding=self.position.shape[1] // 2, groups=HEADS)
        h = h + gelu((place + self.w['wav2vec2.encoder.pos_conv_embed.conv.bias'])[:, :-1])
        b, t, size = h.shape
        for i in range(LAYERS):
            p = f'wav2vec2.encoder.layers.{i}.'
            y = self.norm(h, p + 'layer_norm')
            q, k, v = (self.linear(y, p + f'attention.{n}_proj').reshape(b, t, HEADS, -1).transpose(0, 2, 1, 3)
                       for n in 'qkv')
            y = mx.fast.scaled_dot_product_attention(q, k, v, scale=(size // HEADS) ** -.5)
            h = h + self.linear(y.transpose(0, 2, 1, 3).reshape(b, t, size), p + 'attention.out_proj')
            y = gelu(self.linear(self.norm(h, p + 'final_layer_norm'), p + 'feed_forward.intermediate_dense'))
            h = h + self.linear(y, p + 'feed_forward.output_dense')
        return self.linear(self.norm(h, 'wav2vec2.encoder.layer_norm'), 'lm_head')

    def __call__(self, x):
        out = self.forward(mx.array(x.cpu().numpy()))
        mx.eval(out)
        assert out.dtype == mx.float32
        return Output(torch.from_numpy(np.array(out)))


def main():
    from transformers import Wav2Vec2ForCTC
    a = al.audio(sys.argv[1])[:al.RATE * 120]
    ours = al.emissions(Wav2Vec2(al.MODEL), 'cpu', a, half=False)
    model = Wav2Vec2ForCTC.from_pretrained(al.MODEL, torch_dtype=torch.float32).eval().to('mps')
    theirs = al.emissions(model, 'mps', a, half=False)
    d = np.abs(ours - theirs)[theirs > -5]
    print(f'log-probabilities above -5: mean difference {d.mean():.6f}, largest {d.max():.6f}; '
          f'best letter differs in {(ours.argmax(1) != theirs.argmax(1)).sum()} of {len(ours)} frames')


if __name__ == '__main__':
    main()
