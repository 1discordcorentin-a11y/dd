-- oink.industries
-- lua source: lua/zarev/vp/za0396/ew0396_charge__core.lua
local H = ...
local abs = H.abs
local clamp = H.clamp
local cos = H.cos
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32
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
			r2 = W[18][2]
		else
			r2 = 0
		end
		if K[5] then
			r4 = (r2 * 5.0)
			K[4] = f2i(r4)
		end
		if (not K[6]) then
		else
			r4 = A.RandomAttr[1]
			r2 = (r1 + 0)
			r5 = (r4 * 0)
			r6 = fma(r2, 0.125, r5)
			r5 = (r6 * 6.28318548)
			r2 = floor(r6)
			r7 = cos(r5)
			r5 = A.ScaleAttr[1]
			r8 = (0.0 - r2)
			r2 = (r6 + r8)
			r8 = fma(r7, 0.5, 0.5)
			r7 = (r2 >= 0.5)
			r6 = (r7 and 1.0 or 0.0)
			r7 = fma(r2, (-0.10000000149011612), 1.0)
			r2 = fma(r8, (-0.10000000149011612), 1.0)
			r8 = fma(r6, (-0.10000000149011612), 0.10000000149011612)
			r6 = (r2 * 1)
			r2 = abs(r7)
			r7 = (r2 + (-0.0))
			r2 = mn(0.0, r4)
			r9 = (0.0 - r8)
			r8 = (r9 + 1.0)
			r9 = fma(0, r7, r6)
			r7 = (r2 + (-0.0))
			r2 = clamp(r7, 0.0, 1.0)
			r7 = abs(r8)
			r8 = (r7 + (-0.0))
			r7 = (r2 + r5)
			r2 = fma(0, r8, r9)
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r8 = A.RandomAttr[3]
			r5 = (r4 + r9)
			r6 = (r4 * 2.0)
			r10 = (r9 + r8)
			r11 = (r4 + r8)
			r12 = fma(r5, 0.5, (-0.5))
			r5 = (r9 * 2.0)
			r13 = fma(r10, 0.5, (-0.5))
			r10 = floor(r5)
			r5 = fma(r11, 0.5, (-0.5))
			r11 = floor(r6)
			r6 = (r3 + 0)
			r14 = (r3 + (-0.33000001311302185))
			r15 = fma(r6, 0.87878808951136211, 1.5399999618530273)
			r16 = (r11 < 0.0)
			r17 = (r16 and 1.0 or 0.0)
			r16 = (r11 > 0.0)
			r11 = (r16 and 1.0 or 0.0)
			r16 = (r8 * 2.0)
			r18 = floor(r16)
			r16 = (0.0 - r17)
			r17 = (r16 + r11)
			r11 = fma(r6, 0.87878808951136211, 1.5399999618530273)
			r16 = (r10 < 0.0)
			r19 = (r16 and 1.0 or 0.0)
			r16 = (r10 > 0.0)
			r10 = (r16 and 1.0 or 0.0)
			r16 = fma(r6, 0.87878808951136211, 1.5399999618530273)
			r6 = fma(0, r14, 1.8300000429153442)
			r20 = (r3 + (-0.73000001907348633))
			r21 = fma(0, r14, 1.8300000429153442)
			r22 = (r17 * 0)
			r17 = (r18 < 0.0)
			r23 = (r17 and 1.0 or 0.0)
			r17 = (r18 > 0.0)
			r18 = (r17 and 1.0 or 0.0)
			r17 = fma(r20, (-1.0740744501802268), 1.8300000429153442)
			r24 = (0.0 - r19)
			r19 = (r24 + r10)
			r10 = (r3 >= 0)
			r24 = (r10 and 1.0 or 0.0)
			r10 = fma(r20, (-1.0740744501802268), 1.8300000429153442)
			r25 = (0.0 - r23)
			r23 = (r25 + r18)
			r18 = fma(r24, (-1.5399999618530273), 1.5399999618530273)
			r25 = fma(r20, (-1.0740744501802268), 1.8300000429153442)
			r20 = (r3 >= 0.33000001311302185)
			r26 = (r20 and 1.0 or 0.0)
			r20 = fma(r24, (-1.5399999618530273), 1.5399999618530273)
			r27 = A.InitRotateAttr[1]
			r28 = A.InitRotateAttr[2]
			r29 = A.InitRotateAttr[3]
			r30 = (r5 * 0)
			r5 = fma(r24, (-1.5399999618530273), 1.5399999618530273)
			r31 = (r12 * 0)
			r12 = (0.0 - r26)
			r32 = fma(r24, r12, r24)
			r12 = fma(0, r14, 1.8300000429153442)
			r14 = (r3 >= 0.73000001907348633)
			r24 = (r14 and 1.0 or 0.0)
			r14 = (r13 * 0)
			r13 = fma(r31, 2.0, 0)
			r31 = fma(r11, r32, r18)
			r18 = fma(r15, r32, r5)
			r15 = A.ScaleAttr[2]
			r5 = fma(r30, 2.0, 0)
			r30 = fma(r16, r32, r20)
			r20 = (0.0 - r24)
			r16 = fma(r26, r20, r26)
			r26 = (r3 >= 1)
			r3 = (r26 and 1.0 or 0.0)
			r26 = (r19 * 0)
			r19 = (r5 * r22)
			r20 = fma(r6, r16, r31)
			r6 = A.ScaleAttr[3]
			r31 = (r22 * r29)
			r22 = (0.0 - r3)
			r32 = fma(r24, r22, r24)
			r24 = fma(r21, r16, r18)
			r18 = A.ScaleAttr[4]
			r21 = fma(r12, r16, r30)
			r12 = (r23 * 0)
			r23 = fma(r19, (-2.0), r5)
			r19 = A.LocalVecAttr[1]
			r5 = A.LocalVecAttr[2]
			r16 = A.LocalVecAttr[3]
			r30 = fma(r31, (-2.0), r29)
			r29 = fma(r10, r32, r20)
			r10 = A.LocalPosAttr[1]
			r20 = A.LocalPosAttr[2]
			r31 = A.LocalPosAttr[3]
			r22 = (r1 + D[2][4])
			r11 = fma(r17, r32, r24)
			r24 = fma(r14, 2.0, 0)
			r14 = (r13 * r26)
			r17 = (r26 * r27)
			r26 = fma(r25, r32, r21)
			r21 = (r22 * r22)
			r32 = (r8 + (-0.5))
			r8 = (r24 * r12)
			r25 = (r12 * r28)
			r12 = fma(r14, (-2.0), r13)
			r14 = fma(r17, (-2.0), r27)
			r17 = (r21 * 0)
			r21 = fma(r32, 0, r30)
			r30 = fma(r8, (-2.0), r24)
			r24 = fma(r25, (-2.0), r28)
			r28 = (r4 + (-0.5))
			r4 = (r9 + (-0.5))
			r9 = (r17 * 0.5)
			r25 = (r9 * 0)
			r9 = (r17 * 0.5)
			r8 = (r9 * (-1))
			r9 = (r17 * 0.5)
			r17 = (r9 * 0)
			r9 = fma(r3, 1.5399999618530273, r29)
			r29 = fma(r28, 0, r14)
			r28 = fma(r4, 0, r24)
			r24 = fma(r3, 1.5399999618530273, r26)
			r26 = fma(r22, r19, r25)
			r25 = fma(r22, r16, r17)
			r17 = (r7 * r9)
			r9 = fma(r23, r1, r21)
			r21 = fma(r12, r1, r29)
			r29 = fma(r30, r1, r28)
			r1 = fma(r3, 1.5399999618530273, r11)
			r3 = fma(r22, r5, r8)
			r8 = (r24 * r6)
			r6 = (r2 * r17)
			r17 = fma(r25, r18, r31)
			r25 = (r1 * r15)
			r15 = cos(r9)
			r1 = fma(r26, r18, r10)
			r26 = cos(r21)
			r10 = sin(r21)
			r21 = fma(r3, r18, r20)
			r3 = cos(r29)
			r18 = (r2 * r8)
			r8 = sin(r29)
			K[11] = (r6 * D[3][2])
			r6 = (r2 * r25)
			r2 = (r1 * D[5][1])
			r25 = (r1 * D[6][1])
			r29 = (r1 * D[4][1])
			K[18] = (r18 * D[3][4])
			K[20] = sin(r9)
			K[19] = (r6 * D[3][3])
			r6 = fma(r21, D[5][2], r2)
			r2 = fma(r21, D[6][2], r25)
			r25 = fma(r21, D[4][2], r29)
			r21 = (r26 * r3)
			K[8] = (r15 * r3)
			r29 = (r10 * r3)
			r3 = (r10 * r8)
			K[12] = (r15 * r26)
			r9 = (r26 * r8)
			r26 = fma(r17, D[5][3], r6)
			K[16] = fma(K[20], r21, r3)
			K[17] = fma(K[20], r3, r21)
			r21 = fma(r17, D[6][3], r2)
			r2 = fma(r17, D[4][3], r25)
			r25 = (0.0 - r9)
			K[14] = fma(K[20], r29, r25)
			r25 = (0.0 - r29)
			K[10] = fma(K[20], r9, r25)
			K[21] = (r15 * r10)
			K[7] = (r15 * r8)
			K[13] = (r2 + D[4][4])
			K[15] = (r26 + D[5][4])
			K[9] = (r21 + D[6][4])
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
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[11] * r8)
			r8 = (K[19] * r5)
			r5 = (K[18] * r7)
			r7 = (0.0 - r8)
			r9 = (K[20] * r7)
			r7 = (K[12] * r8)
			r10 = fma(K[8], r6, r9)
			r9 = (K[21] * r8)
			r8 = fma(K[16], r6, r7)
			r7 = fma(K[7], r5, r10)
			r10 = fma(K[14], r6, r9)
			r6 = fma(K[10], r5, r8)
			r8 = (r7 * W[12][1])
			r9 = fma(K[17], r5, r10)
			r10 = (r7 * W[13][1])
			r5 = (r7 * W[14][1])
			r7 = fma(r6, W[12][2], r8)
			r8 = fma(r6, W[13][2], r10)
			r10 = fma(r6, W[14][2], r5)
			r5 = fma(r9, W[12][3], r7)
			r7 = fma(r9, W[13][3], r8)
			r8 = (r5 + W[12][4])
			r5 = fma(r9, W[14][3], r10)
			r9 = (r7 + W[13][4])
			r7 = (K[13] + r8)
			r8 = (r5 + W[14][4])
			r5 = (K[15] + r9)
			r9 = (r7 * W[11][1])
			r10 = (r7 * W[10][1])
			r6 = (r7 * W[9][1])
			r11 = (r7 * W[8][1])
			r7 = (K[9] + r8)
			r8 = fma(r5, W[11][2], r9)
			r9 = fma(r5, W[10][2], r10)
			r10 = fma(r5, W[9][2], r6)
			r6 = fma(r5, W[8][2], r11)
			r5 = fma(r7, W[11][3], r8)
			r8 = fma(r7, W[10][3], r9)
			r9 = fma(r7, W[9][3], r10)
			r10 = fma(r7, W[8][3], r6)
			r7 = (r5 + W[11][4])
			r5 = (r8 + W[10][4])
			r8 = (r9 + W[9][4])
			r9 = (r10 + W[8][4])
			r3 = r9
			r4 = r8
			r1 = r5
			r2 = r7
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

