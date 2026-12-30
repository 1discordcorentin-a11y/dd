-- oink.industries
-- lua source: lua/zarev/vp/za0414/ew0414_ready__core_child_02.lua
local H = ...
local abs = H.abs
local band = H.band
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28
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
			r2 = (r1 + 15)
			r5 = (r4 * 1)
			r6 = fma(r2, 0.10000000000000001, r5)
			r5 = (r6 * 6.28318548)
			r2 = floor(r6)
			r7 = cos(r5)
			r5 = A.ScaleAttr[1]
			r8 = (0.0 - r2)
			r2 = (r6 + r8)
			r8 = fma(r7, 0.5, 0.5)
			r7 = (r2 >= 0.5)
			r6 = (r7 and 1.0 or 0.0)
			r7 = fma(r2, (-0.20000000298023224), 1.0)
			r2 = fma(r8, (-0.20000000298023224), 1.0)
			r8 = fma(r6, (-0.20000000298023224), 0.20000000298023224)
			r6 = mn(0.0, r4)
			r9 = abs(r7)
			r7 = (r9 + (-0.0))
			r9 = (r2 * 0)
			r2 = (0.0 - r8)
			r8 = (r2 + 1.0)
			r2 = (r6 + (-0.0))
			r6 = clamp(r2, 0.0, 1.0)
			r2 = fma(0, r7, r9)
			r9 = abs(r8)
			r8 = (r9 + (-0.0))
			r9 = (r6 + r5)
			r6 = fma(1, r8, r2)
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.RandomAttr[2]
			r8 = (r4 * 2.0)
			r5 = floor(r8)
			r8 = A.RandomAttr[3]
			r7 = (r2 * 2.0)
			r10 = floor(r7)
			r7 = (r5 < 0.0)
			r11 = (r7 and 1.0 or 0.0)
			r7 = (r5 > 0.0)
			r5 = (r7 and 1.0 or 0.0)
			r7 = (r8 * 2.0)
			r12 = (r3 + (-0.12999999523162842))
			r13 = floor(r7)
			r7 = (r3 + 0)
			r14 = (0.0 - r11)
			r11 = (r14 + r5)
			r5 = (r10 < 0.0)
			r14 = (r5 and 1.0 or 0.0)
			r5 = fma(0.88000011444091797, r12, 1)
			r15 = (r10 > 0.0)
			r10 = (r15 and 1.0 or 0.0)
			r15 = (r3 + (-0.37999999523162842))
			r16 = fma(r7, 1.8461539872299335, 0.75999999046325684)
			r17 = fma(r7, 1.8461539872299335, 0.75999999046325684)
			r7 = fma(0.88000011444091797, r12, 1)
			r12 = (r11 * 0)
			r11 = (r13 < 0.0)
			r18 = (r11 and 1.0 or 0.0)
			r11 = fma(0.12903213401738955, r15, 1.2200000286102295)
			r19 = (r13 > 0.0)
			r13 = (r19 and 1.0 or 0.0)
			r19 = fma(0.12903213401738955, r15, 1.2200000286102295)
			r15 = (r4 + r2)
			r20 = (r4 + r8)
			r21 = (0.0 - r14)
			r14 = (r21 + r10)
			r10 = (0.0 - r18)
			r18 = (r10 + r13)
			r13 = (r3 >= 0)
			r10 = (r13 and 1.0 or 0.0)
			r13 = fma(r15, 0.5, (-0.5))
			r15 = A.InitRotateAttr[1]
			r21 = A.InitRotateAttr[2]
			r22 = A.InitRotateAttr[3]
			r23 = (r3 >= 0.12999999523162842)
			r24 = (r23 and 1.0 or 0.0)
			r23 = fma(r20, 0.5, (-0.5))
			r20 = (r2 + r8)
			r25 = fma(r10, (-0.75999999046325684), 0.75999999046325684)
			r26 = (r13 * 0)
			r13 = (r23 * 0)
			r23 = fma(r20, 0.5, (-0.5))
			r20 = fma(r10, (-0.75999999046325684), 0.75999999046325684)
			r27 = (0.0 - r24)
			r28 = fma(r10, r27, r10)
			r10 = (r3 >= 0.37999999523162842)
			r27 = (r10 and 1.0 or 0.0)
			r10 = fma(r13, 2.0, 0)
			r13 = (r3 >= 1)
			r3 = (r13 and 1.0 or 0.0)
			r13 = (r23 * 0)
			r23 = fma(r26, 2.0, 0)
			r26 = fma(r16, r28, r25)
			r16 = (0.0 - r27)
			r25 = fma(r24, r16, r24)
			r24 = fma(r17, r28, r20)
			r17 = (r10 * r12)
			r28 = fma(r13, 2.0, 0)
			r13 = (r14 * 0)
			r14 = (r12 * r22)
			r12 = fma(r7, r25, r26)
			r7 = (0.0 - r3)
			r26 = fma(r27, r7, r27)
			r7 = fma(r5, r25, r24)
			r24 = (r18 * 0)
			r18 = fma(r14, (-2.0), r22)
			r22 = fma(r11, r26, r12)
			r11 = fma(r19, r26, r7)
			r19 = (r23 * r13)
			r7 = (r28 * r24)
			r26 = (r13 * r15)
			r13 = (r24 * r21)
			r24 = (r8 + (-0.5))
			r8 = fma(r17, (-2.0), r10)
			r17 = A.ScaleAttr[2]
			r10 = fma(r26, (-2.0), r15)
			r26 = fma(r13, (-2.0), r21)
			r21 = (r4 + (-0.5))
			r4 = (r2 + (-0.5))
			r2 = fma(r24, 0, r18)
			r18 = fma(r3, 1.2999999523162842, r22)
			r22 = fma(r3, 1.2999999523162842, r11)
			r3 = fma(r19, (-2.0), r23)
			r23 = fma(r7, (-2.0), r28)
			r28 = fma(r21, 0, r10)
			r21 = fma(r4, 0, r26)
			r4 = (r6 * D[3][2])
			r26 = (r1 + D[2][4])
			r10 = fma(r8, r1, r2)
			r8 = A.ScaleAttr[4]
			r2 = (r6 * D[3][3])
			r6 = fma(r3, r1, r28)
			r28 = A.LocalVecAttr[1]
			r3 = A.LocalVecAttr[2]
			r7 = A.LocalVecAttr[3]
			r19 = fma(r23, r1, r21)
			r21 = (r18 * r4)
			r4 = A.LocalPosAttr[1]
			r18 = A.LocalPosAttr[2]
			r23 = A.LocalPosAttr[3]
			r1 = (r26 * r26)
			r11 = (r22 * r2)
			r22 = cos(r10)
			r2 = sin(r10)
			K[12] = (r9 * r21)
			r9 = sin(r6)
			r21 = cos(r6)
			r6 = (r1 * 0)
			r1 = sin(r19)
			K[8] = (r11 * r17)
			r17 = cos(r19)
			r19 = (r6 * 0.5)
			r11 = (r19 * (-1))
			r19 = (r6 * 0.5)
			r10 = (r19 * 0)
			r19 = (r6 * 0.5)
			r6 = (r19 * 0)
			r19 = fma(r26, r28, r6)
			r28 = (r9 * r1)
			K[16] = (r22 * r21)
			r6 = (r21 * r17)
			K[17] = (r22 * r17)
			K[11] = (0.0 - r2)
			K[13] = (r22 * r9)
			r22 = (r9 * r17)
			r9 = (r21 * r1)
			K[10] = fma(r2, r6, r28)
			r6 = fma(r26, r3, r11)
			r11 = fma(r19, r8, r4)
			r19 = (0.0 - r9)
			K[14] = fma(r2, r22, r19)
			r2 = fma(r26, r7, r10)
			r26 = fma(r6, r8, r18)
			r6 = (r11 * D[4][1])
			r18 = fma(r2, r8, r23)
			r23 = (r11 * D[5][1])
			r8 = fma(r26, D[4][2], r6)
			r6 = (r11 * D[6][1])
			r11 = fma(r26, D[5][2], r23)
			r23 = fma(r18, D[4][3], r8)
			r8 = fma(r26, D[6][2], r6)
			r6 = fma(r18, D[5][3], r11)
			K[9] = (r23 + D[4][4])
			r23 = fma(r18, D[6][3], r8)
			K[7] = (r6 + D[5][4])
			K[15] = (r23 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14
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
			r5 = i2f(vid)
			r6 = band(f2i(r5), 1)
			r7 = (r6 ~= 0)
			r6 = band(f2i(r5), 2)
			r5 = (r6 ~= 0)
			if r5 then
				r6 = 0.5
			else
				r6 = 0
			end
			r8 = r6
			if r7 then
				r6 = 0.5
			else
				r6 = 0
			end
			r9 = r6
			if (not r7) then
				r9 = (-0.5)
			end
			if (not r5) then
				r8 = (-0.5)
			end
			r5 = fma(0.5, 0, r9)
			r9 = fma(0.5, 0, r8)
			r8 = (K[8] * r9)
			r9 = (K[12] * r5)
			r5 = (r8 * K[11])
			r7 = (r8 * K[16])
			r6 = fma(r9, K[17], r5)
			r5 = (r8 * K[13])
			r8 = fma(r9, K[10], r7)
			r7 = (0.0 + r6)
			r6 = fma(r9, K[14], r5)
			r9 = (0.0 + r8)
			r8 = (r7 * W[12][1])
			r5 = (0.0 + r6)
			r6 = (r7 * W[13][1])
			r10 = fma(r9, W[12][2], r8)
			r8 = (r7 * W[14][1])
			r7 = fma(r9, W[13][2], r6)
			r6 = fma(r5, W[12][3], r10)
			r10 = fma(r9, W[14][2], r8)
			r8 = fma(r5, W[13][3], r7)
			r7 = (r6 + W[12][4])
			r6 = fma(r5, W[14][3], r10)
			r5 = (r8 + W[13][4])
			r8 = (K[9] + r7)
			r7 = (r6 + W[14][4])
			r6 = (K[7] + r5)
			r5 = (r8 * W[0][1])
			r10 = (r8 * W[1][1])
			r9 = (K[15] + r7)
			r7 = (r8 * W[2][1])
			r11 = (r8 * W[9][1])
			r12 = (r8 * W[8][1])
			r13 = fma(r6, W[0][2], r5)
			r5 = fma(r6, W[1][2], r10)
			r10 = (r8 * W[11][1])
			r14 = fma(r6, W[2][2], r7)
			r7 = (r8 * W[3][1])
			r8 = fma(r6, W[9][2], r11)
			r11 = fma(r9, W[0][3], r13)
			r13 = fma(r9, W[1][3], r5)
			r5 = fma(r6, W[8][2], r12)
			r12 = fma(r9, W[2][3], r14)
			r14 = fma(r6, W[3][2], r7)
			r7 = fma(r9, W[9][3], r8)
			r8 = (r11 + W[0][4])
			r11 = (r13 + W[1][4])
			r13 = fma(r6, W[11][2], r10)
			r10 = (r12 + W[2][4])
			r12 = fma(r9, W[3][3], r14)
			r14 = fma(r9, W[8][3], r5)
			r5 = (r8 * W[7][1])
			r6 = (r8 * W[6][1])
			r8 = (r7 + W[9][4])
			r7 = (r10 + 1)
			r10 = (r12 + W[3][4])
			r12 = fma(r9, W[11][3], r13)
			r13 = fma(r11, W[7][2], r5)
			r5 = fma(r11, W[6][2], r6)
			r6 = (r14 + W[8][4])
			r14 = (r12 + W[11][4])
			r12 = fma(r7, W[7][3], r13)
			r13 = fma(r7, W[6][3], r5)
			r5 = fma(r10, W[7][4], r12)
			r12 = fma(r10, W[6][4], r13)
			r13 = (1.0 / r5)
			r5 = (r12 * r13)
			r12 = (r5 * r14)
			r2 = r6
			r4 = r8
			r1 = r12
			r3 = r14
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

