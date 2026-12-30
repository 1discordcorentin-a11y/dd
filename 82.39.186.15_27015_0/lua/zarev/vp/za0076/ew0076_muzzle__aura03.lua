-- oink.industries
-- lua source: lua/zarev/vp/za0076/ew0076_muzzle__aura03.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local sin = H.sin
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22
	r1 = A.LocalVecAttr[4]
	K[1] = (r1 > D[2][1])
	K[2] = (not K[1])
	if K[1] then
		r2 = W[18][2]
	else
		r2 = 0
	end
	if K[1] then
		r3 = (r2 * 5.0)
		K[3] = f2i(r3)
	else
		K[3] = 0
	end
	K[4] = K[3]
	if (not K[2]) then
	else
		r3 = (0.0 - r1)
		r1 = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r2 = trunc(r3)
		r3 = toint(r2)
		K[5] = (r1 >= r3)
		K[6] = (not K[5])
		if K[5] then
			r3 = W[18][2]
		else
			r3 = 0
		end
		if K[5] then
			r2 = (r3 * 5.0)
			K[4] = f2i(r2)
		end
		if (not K[6]) then
		else
			r2 = A.RandomAttr[2]
			r3 = A.RandomAttr[1]
			r4 = A.RandomAttr[3]
			r5 = A.ScaleAttr[4]
			r6 = (r3 + r2)
			r7 = (r2 + r4)
			r8 = (r3 + r4)
			r9 = fma(r6, 0.5, (-0.5))
			r6 = fma(r7, 0.5, (-0.5))
			r7 = fma(r8, 0.5, (-0.5))
			r8 = A.ScaleAttr[1]
			r10 = A.ScaleAttr[2]
			r11 = A.ScaleAttr[3]
			r12 = (r9 * 0)
			r9 = (r6 * 0)
			r6 = (r7 * 0)
			r7 = (r2 * 2.0)
			r13 = floor(r7)
			r7 = (r4 * 2.0)
			r14 = (r11 * 1.0900000333786011)
			r11 = floor(r7)
			r7 = (r10 * 1.0900000333786011)
			r10 = (r3 * 2.0)
			r15 = floor(r10)
			r10 = (r13 < 0.0)
			r16 = (r10 and 1.0 or 0.0)
			r10 = (r1 + D[2][4])
			r17 = (r13 > 0.0)
			r13 = (r17 and 1.0 or 0.0)
			K[12] = (r7 * D[3][3])
			K[14] = (r14 * D[3][4])
			r14 = mn(0.0, r3)
			r7 = (r11 < 0.0)
			r17 = (r7 and 1.0 or 0.0)
			r7 = (r14 + (-0.0))
			r14 = clamp(r7, 0.0, 1.0)
			r7 = (r11 > 0.0)
			r11 = (r7 and 1.0 or 0.0)
			r7 = (0.0 - r16)
			r16 = (r7 + r13)
			r7 = (r15 < 0.0)
			r13 = (r7 and 1.0 or 0.0)
			r7 = (r15 > 0.0)
			r15 = (r7 and 1.0 or 0.0)
			r7 = (r14 + r8)
			r14 = (0.0 - r17)
			r17 = (r14 + r11)
			r11 = (0.0 - r13)
			r13 = (r11 + r15)
			r11 = fma(r12, 2.0, 0)
			r12 = fma(r9, 2.0, 0)
			r9 = fma(r6, 2.0, 0)
			r6 = (r7 * 1.0900000333786011)
			r7 = (r16 * 0)
			r16 = (r17 * 0)
			r17 = (r13 * 0)
			K[7] = (r6 * D[3][2])
			r6 = (r11 * r7)
			r13 = A.InitRotateAttr[1]
			r15 = A.InitRotateAttr[2]
			r14 = A.InitRotateAttr[3]
			r8 = (r12 * r16)
			r18 = fma(r6, (-2.0), r11)
			r6 = (r9 * r17)
			r11 = fma(r8, (-2.0), r12)
			r8 = fma(r6, (-2.0), r9)
			r6 = A.LocalPosAttr[1]
			r9 = A.LocalPosAttr[2]
			r12 = A.LocalPosAttr[3]
			r19 = (r7 * r13)
			r7 = (r16 * r15)
			r16 = A.LocalVecAttr[1]
			r20 = A.LocalVecAttr[2]
			r21 = A.LocalVecAttr[3]
			r22 = (r17 * r14)
			r17 = fma(r19, (-2.0), r13)
			r19 = fma(r7, (-2.0), r15)
			r15 = fma(r22, (-2.0), r14)
			r14 = (r10 * (-0.074000599547213899))
			r22 = exp2(r14)
			r14 = fma((-19.495720694526682), r22, 19.495720694526682)
			r22 = (0.0 - r14)
			r14 = (r10 + r22)
			r22 = (r14 * 19.999995231629555)
			r14 = (r22 * 0)
			r22 = (r14 * 0)
			r7 = (r14 * (-1))
			r13 = (r14 * 0)
			r14 = (r10 * (-0.074000599547213899))
			r10 = exp2(r14)
			r14 = fma(r10, (-19.999995231629555), 19.999995231629555)
			r10 = (r4 + (-0.5))
			r4 = (r3 + (-0.5))
			r3 = (r2 + (-0.5))
			r2 = fma(r14, r16, r22)
			r22 = fma(r14, r21, r13)
			r13 = fma(r10, 0, r15)
			r10 = fma(r4, 0, r17)
			r17 = fma(r3, 6.2831854820251465, r19)
			r19 = fma(r14, r20, r7)
			r7 = fma(r8, r1, r13)
			r8 = fma(r18, r1, r10)
			r18 = fma(r11, r1, r17)
			r17 = fma(r2, r5, r6)
			r2 = fma(r19, r5, r9)
			r9 = fma(r22, r5, r12)
			r22 = sin(r8)
			r12 = (r17 * D[6][1])
			r5 = cos(r8)
			r8 = cos(r18)
			r19 = (r17 * D[4][1])
			r6 = sin(r18)
			r18 = (r17 * D[5][1])
			r17 = cos(r7)
			r11 = fma(r2, D[6][2], r12)
			r12 = sin(r7)
			r7 = fma(r2, D[4][2], r19)
			r19 = fma(r2, D[5][2], r18)
			r2 = (r22 * r8)
			r18 = (r5 * r8)
			K[18] = (r17 * r22)
			r1 = (r22 * r6)
			K[20] = (r17 * r5)
			K[19] = (r17 * r8)
			r8 = (r5 * r6)
			K[21] = (r17 * r6)
			r6 = fma(r9, D[5][3], r19)
			r19 = fma(r9, D[6][3], r11)
			r11 = fma(r9, D[4][3], r7)
			r9 = (0.0 - r8)
			K[13] = fma(r12, r2, r9)
			K[15] = fma(r12, r18, r1)
			K[16] = (0.0 - r12)
			K[11] = fma(r12, r1, r18)
			r1 = (0.0 - r2)
			K[9] = fma(r12, r8, r1)
			K[10] = (r11 + D[4][4])
			K[17] = (r6 + D[5][4])
			K[8] = (r19 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 0
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r4 = 0
			r3 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[12] * r5)
			r5 = (K[14] * r7)
			r7 = (K[7] * r8)
			r8 = (r6 * K[16])
			r9 = (r6 * K[18])
			r10 = (r6 * K[20])
			r6 = fma(r7, K[19], r8)
			r8 = fma(r7, K[13], r9)
			r9 = fma(r7, K[15], r10)
			r10 = fma(r5, K[9], r9)
			r9 = fma(K[21], r5, r6)
			r6 = fma(r5, K[11], r8)
			r5 = (r9 * W[13][1])
			r8 = (r9 * W[12][1])
			r7 = (r9 * W[14][1])
			r9 = fma(r10, W[12][2], r8)
			r8 = fma(r10, W[13][2], r5)
			r5 = fma(r10, W[14][2], r7)
			r10 = fma(r6, W[12][3], r9)
			r9 = (r10 + W[12][4])
			r10 = fma(r6, W[13][3], r8)
			r8 = (K[10] + r9)
			r9 = (r10 + W[13][4])
			r10 = (K[17] + r9)
			r9 = fma(r6, W[14][3], r5)
			r6 = (r9 + W[14][4])
			r9 = (r8 * W[9][1])
			r5 = (r8 * W[8][1])
			r7 = (K[8] + r6)
			r6 = fma(r10, W[9][2], r9)
			r9 = (r8 * W[10][1])
			r11 = (r8 * W[11][1])
			r8 = fma(r7, W[9][3], r6)
			r6 = fma(r10, W[8][2], r5)
			r5 = fma(r10, W[10][2], r9)
			r9 = fma(r10, W[11][2], r11)
			r11 = fma(r7, W[8][3], r6)
			r6 = (r8 + W[9][4])
			r8 = fma(r7, W[10][3], r5)
			r5 = fma(r7, W[11][3], r9)
			r9 = (r11 + W[8][4])
			r11 = (r8 + W[10][4])
			r8 = (r5 + W[11][4])
			r2 = r9
			r4 = r6
			r1 = r11
			r3 = r8
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

