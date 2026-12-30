-- oink.industries
-- lua source: lua/zarev/vp/za0408/ew0408_bullet__shell.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sin = H.sin
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30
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
		r3 = r1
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
			r4 = A.RandomAttr[2]
			r2 = A.RandomAttr[3]
			r5 = A.RandomAttr[1]
			r6 = (r4 + r2)
			r7 = fma(r6, 0.5, (-0.5))
			r6 = (r5 + r4)
			r8 = (r5 + r2)
			r9 = fma(r6, 0.5, (-0.5))
			r6 = fma(r8, 0.5, (-0.5))
			r8 = A.ScaleAttr[1]
			r10 = A.ScaleAttr[2]
			r11 = A.ScaleAttr[3]
			r12 = mn(0.0, r5)
			r13 = (D[8][1] * D[8][1])
			r14 = (r12 + (-0.0))
			r12 = clamp(r14, 0.0, 1.0)
			r14 = (r11 * 1)
			r11 = fma(D[8][2], D[8][2], r13)
			r13 = (D[10][1] * D[10][1])
			r15 = (r2 * 2.0)
			r16 = (r12 + r8)
			r12 = fma(D[10][2], D[10][2], r13)
			r13 = floor(r15)
			r15 = (D[9][1] * D[9][1])
			r8 = (r4 * 2.0)
			r17 = floor(r8)
			r8 = fma(D[9][2], D[9][2], r15)
			r15 = (r5 * 2.0)
			r18 = floor(r15)
			r15 = (r13 < 0.0)
			r19 = (r15 and 1.0 or 0.0)
			K[13] = (r14 * D[3][4])
			r14 = (r13 > 0.0)
			r13 = (r14 and 1.0 or 0.0)
			r14 = fma(D[8][3], D[8][3], r11)
			r11 = (0.0 - r19)
			r19 = (r11 + r13)
			r11 = fma(D[10][3], D[10][3], r12)
			r12 = r11
			r13 = sqrt(r11)
			r15 = (r7 * 0)
			r7 = (r17 < 0.0)
			r20 = (r7 and 1.0 or 0.0)
			r7 = (r6 * 0)
			r6 = (r17 > 0.0)
			r17 = (r6 and 1.0 or 0.0)
			r6 = fma(D[9][3], D[9][3], r8)
			r8 = (r18 < 0.0)
			r21 = (r8 and 1.0 or 0.0)
			r8 = sqrt(r6)
			r22 = (r18 > 0.0)
			r18 = (r22 and 1.0 or 0.0)
			r22 = (0.0 - r20)
			r20 = (r22 + r17)
			r17 = (r9 * 0)
			r9 = sqrt(r14)
			r22 = (0.0 - r21)
			r21 = (r22 + r18)
			r18 = fma(r15, 2.0, 0)
			r15 = fma(r7, 2.0, 0)
			r7 = A.InitRotateAttr[1]
			r22 = A.InitRotateAttr[2]
			r23 = A.InitRotateAttr[3]
			r24 = fma(r17, 2.0, 0)
			K[19] = (r8 > 0.0)
			r8 = (r20 * 0)
			r20 = (r9 > 0.0)
			r9 = (r19 * 0)
			r19 = (r13 > 0.0)
			r13 = (r8 * r7)
			r17 = (r21 * 0)
			r21 = (r9 * r22)
			r25 = (r24 * r8)
			r8 = (r18 * r9)
			r9 = fma(r13, (-2.0), r7)
			r13 = (r17 * r23)
			r7 = fma(r21, (-2.0), r22)
			r22 = A.ScaleAttr[4]
			r21 = fma(r25, (-2.0), r24)
			r24 = fma(r13, (-2.0), r23)
			r23 = fma(r8, (-2.0), r18)
			r18 = (r15 * r17)
			r17 = (r1 + D[2][4])
			r8 = (r10 * 1)
			r10 = fma(r18, (-2.0), r15)
			r15 = (r16 * 1)
			r16 = A.LocalVecAttr[1]
			r18 = A.LocalVecAttr[2]
			r13 = A.LocalVecAttr[3]
			r25 = (r17 * r17)
			K[25] = (r8 * D[3][3])
			K[26] = (r15 * D[3][2])
			r15 = (r25 * 0)
			r25 = (r15 * 0.5)
			r8 = (r25 * (-1))
			r25 = (r15 * 0.5)
			r26 = (r25 * 0)
			r25 = (r5 + (-0.5))
			r27 = (r15 * 0.5)
			r15 = (r27 * 0)
			r27 = (r2 + (-0.5))
			r2 = A.LocalPosAttr[1]
			r28 = A.LocalPosAttr[2]
			r29 = A.LocalPosAttr[3]
			r30 = fma(r25, 0, r9)
			r25 = (r4 + (-0.5))
			r4 = fma(r27, 0, r24)
			r27 = fma(r17, r16, r15)
			r15 = fma(r17, r18, r8)
			r8 = fma(r17, r13, r26)
			r26 = fma(r25, 0, r7)
			r25 = fma(r10, r1, r4)
			r10 = fma(r15, r22, r28)
			r28 = fma(r21, r1, r30)
			r21 = fma(r23, r1, r26)
			r1 = fma(r27, r22, r2)
			r27 = fma(r8, r22, r29)
			r29 = sin(r28)
			r22 = cos(r28)
			r28 = cos(r21)
			r8 = (r1 * D[6][1])
			r2 = sin(r21)
			r21 = (r1 * D[5][1])
			r26 = cos(r25)
			r23 = (r1 * D[4][1])
			r1 = sin(r25)
			r25 = fma(r10, D[6][2], r8)
			r8 = fma(r10, D[5][2], r21)
			r21 = fma(r10, D[4][2], r23)
			r23 = (r22 * r28)
			r10 = (r29 * r2)
			r30 = (r29 * r28)
			r15 = (r22 * r2)
			K[27] = (r26 * r29)
			K[30] = (r26 * r22)
			K[29] = (r26 * r28)
			K[7] = (r26 * r2)
			K[8] = fma(r1, r23, r10)
			K[14] = fma(r1, r10, r23)
			r10 = (0.0 - r15)
			K[9] = fma(r1, r30, r10)
			r10 = (0.0 - r30)
			K[24] = fma(r1, r15, r10)
			K[10] = (0.0 - r1)
			r1 = fma(r27, D[6][3], r25)
			r25 = fma(r27, D[5][3], r8)
			r8 = fma(r27, D[4][3], r21)
			r27 = fma(r5, 0, 2)
			r5 = r27
			if r20 then
				r27 = rsq(r14)
				r14 = r27
			else
				r14 = 0
			end
			r27 = r14
			if K[19] then
				r21 = rsq(r6)
				r6 = r21
			else
				r6 = 0
			end
			if r20 then
				r21 = (r14 * D[8][1])
				K[23] = r21
			else
				K[23] = 0
			end
			if r20 then
				r21 = (r14 * D[9][1])
				r15 = r21
			else
				r15 = 0
			end
			K[31] = r15
			if r20 then
				r15 = (r14 * D[10][1])
				r27 = r15
			end
			K[18] = r27
			if (not r20) then
				K[31] = 0
			end
			if (not r20) then
				K[18] = 0
			end
			if K[19] then
				r20 = (r6 * D[8][2])
				r3 = r20
			end
			K[11] = r3
			if (not K[19]) then
				K[11] = 0
			end
			if K[19] then
				r3 = (r6 * D[9][2])
				r5 = r3
			end
			K[15] = r5
			if K[19] then
				K[20] = (r6 * D[10][2])
			end
			if (not K[19]) then
				K[15] = 0
			end
			if r19 then
				r6 = rsq(r11)
				r11 = r6
			else
				r11 = 0
			end
			if (not r19) then
				r12 = 0
			end
			K[17] = r12
			if r19 then
				r12 = (r11 * D[9][3])
				K[22] = r12
			else
				K[22] = 0
			end
			if r19 then
				r12 = (r11 * D[8][3])
				K[17] = r12
			end
			if r19 then
				r12 = (r11 * D[10][3])
				r11 = r12
			else
				r11 = 1.4012984643248171e-45
			end
			K[12] = r11
			if (not r19) then
				K[12] = 0
			end
			K[21] = (r8 + D[4][4])
			K[16] = (r25 + D[5][4])
			K[28] = (r1 + D[6][4])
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
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r3 = 0
			r2 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[13] * r7)
			r7 = (K[26] * r6)
			r6 = (K[25] * r8)
			r8 = (r6 * K[10])
			r9 = fma(r7, K[29], r8)
			r8 = (r6 * K[30])
			r10 = (r6 * K[27])
			r11 = (0.0 * r6)
			r6 = fma(r7, K[9], r10)
			r10 = fma(0.0, r7, r11)
			r11 = fma(r7, K[8], r8)
			r7 = fma(K[7], r5, r9)
			r9 = fma(K[24], r5, r11)
			r11 = (0.0 + r7)
			r7 = r11
			r8 = fma(0.0, r5, r10)
			r10 = fma(K[14], r5, r6)
			r6 = (0.0 + r9)
			r9 = (r11 * K[23])
			r5 = (r11 * K[31])
			r12 = (r11 * K[18])
			if K[19] then
				r7 = K[20]
			end
			r11 = r7
			if (not K[19]) then
				r11 = 0
			end
			r7 = fma(r6, K[11], r9)
			r9 = fma(r6, K[15], r5)
			r5 = fma(r6, r11, r12)
			r11 = (0.0 + r10)
			r10 = fma(r11, K[22], r9)
			r9 = fma(r11, K[12], r5)
			r5 = fma(r11, K[17], r7)
			r7 = (r8 + 1.0)
			r8 = fma(K[16], r7, r10)
			r10 = fma(K[21], r7, r5)
			r5 = (r10 * W[0][1])
			r11 = fma(K[28], r7, r9)
			r7 = (r10 * W[1][1])
			r9 = fma(r8, W[0][2], r5)
			r5 = fma(r8, W[1][2], r7)
			r7 = fma(r11, W[0][3], r9)
			r9 = fma(r11, W[1][3], r5)
			r5 = (r7 + W[0][4])
			r7 = (r9 + W[1][4])
			r9 = (r10 * W[2][1])
			r6 = (r5 * W[6][1])
			r12 = (r5 * W[7][1])
			r5 = fma(r7, W[6][2], r6)
			r6 = (r10 * W[3][1])
			r13 = fma(r7, W[7][2], r12)
			r7 = fma(r8, W[2][2], r9)
			r9 = fma(r11, W[2][3], r7)
			r7 = fma(r8, W[3][2], r6)
			r6 = (r10 * W[11][1])
			r12 = (r10 * W[9][1])
			r14 = (r10 * W[8][1])
			r10 = (r9 + W[2][4])
			r9 = fma(r11, W[3][3], r7)
			r7 = fma(r8, W[9][2], r12)
			r12 = fma(r8, W[8][2], r14)
			r14 = (r10 + 0.019999999552965164)
			r10 = (r9 + W[3][4])
			r9 = fma(r11, W[9][3], r7)
			r7 = fma(r11, W[8][3], r12)
			r12 = fma(r14, W[7][3], r13)
			r13 = fma(r14, W[6][3], r5)
			r14 = fma(r8, W[11][2], r6)
			r6 = fma(r10, W[7][4], r12)
			r12 = fma(r10, W[6][4], r13)
			r13 = (1.0 / r6)
			r6 = fma(r11, W[11][3], r14)
			r14 = (r9 + W[9][4])
			r9 = (r6 + W[11][4])
			r6 = (r7 + W[8][4])
			r4 = r6
			r3 = r14
			r14 = (r12 * r13)
			r12 = (r14 * r9)
			r1 = r12
			r2 = r9
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

