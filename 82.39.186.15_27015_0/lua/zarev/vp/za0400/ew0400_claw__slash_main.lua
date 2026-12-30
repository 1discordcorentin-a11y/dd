-- oink.industries
-- lua source: lua/zarev/vp/za0400/ew0400_claw__slash_main.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31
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
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r2)
			r8 = mn(0.0, r4)
			r9 = sqrt(r6)
			r10 = fma(D[10][3], D[10][3], r5)
			r5 = A.ScaleAttr[1]
			r11 = (r8 + (-0.0))
			r8 = clamp(r11, 0.0, 1.0)
			r11 = sqrt(r10)
			r12 = (r7 > 0.0)
			r7 = (r9 > 0.0)
			r9 = (r11 > 0.0)
			r11 = r5
			if r12 then
				r13 = rsq(r2)
				r2 = r13
			else
				r2 = 0
			end
			r13 = (r8 + r5)
			r5 = r2
			if r7 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if (not r12) then
				r5 = 0
			end
			K[24] = r5
			if (not r12) then
				r11 = 0
			end
			K[16] = r11
			if r9 then
				r11 = rsq(r10)
				r10 = r11
			else
				r10 = 0
			end
			r11 = r10
			if r12 then
				r10 = (r5 * D[8][1])
				K[16] = r10
			end
			if r12 then
				r10 = (r5 * D[9][1])
				K[12] = r10
			else
				K[12] = 0
			end
			if r7 then
				r10 = (r6 * D[8][2])
				r8 = r10
			else
				r8 = 0
			end
			K[17] = r8
			if r7 then
				r8 = (r6 * D[9][2])
				r10 = r8
			else
				r10 = 0
			end
			K[14] = r10
			if r12 then
				r12 = (r5 * D[10][1])
				K[24] = r12
			end
			if r7 then
				r12 = (r6 * D[10][2])
				r2 = r12
			end
			K[22] = r2
			if (not r7) then
				K[22] = 0
			end
			if (not r7) then
				K[14] = 0
			end
			if (not r7) then
				K[17] = 0
			end
			if (not r9) then
				r11 = 0
			end
			K[15] = r11
			if r9 then
				r7 = (r11 * D[8][3])
				K[26] = r7
			else
				K[26] = 0
			end
			if r9 then
				r7 = (r11 * D[9][3])
				K[25] = r7
			else
				K[25] = 0
			end
			if r9 then
				r9 = (r11 * D[10][3])
				K[15] = r9
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r11 = A.RandomAttr[3]
			r7 = (r4 * 2.0)
			r2 = (r4 + r9)
			r12 = floor(r7)
			r7 = (r9 + r11)
			r6 = (r4 + r11)
			r5 = fma(r2, 0.5, (-0.5))
			r2 = fma(r7, 0.5, (-0.5))
			r7 = fma(r6, 0.5, (-0.5))
			r6 = (r11 * 2.0)
			r10 = (r12 > 0.0)
			r8 = (r10 and 1.0 or 0.0)
			r10 = floor(r6)
			r6 = (r9 * 2.0)
			r14 = floor(r6)
			r6 = (r3 + (-0.090000003576278687))
			r15 = (r3 + 0)
			r16 = (r5 * 0)
			r5 = (r12 < 0.0)
			r12 = (r5 and 1.0 or 0.0)
			r5 = (r2 * 0)
			r2 = fma(0, r6, 1)
			r17 = fma(1.7777779985357127, r6, 0.8399999737739563)
			r18 = fma(0, r6, 1)
			r6 = fma(r15, 0, 1)
			r19 = fma(r15, 4.8888883369940519, 0.40000000596046448)
			r20 = (r14 < 0.0)
			r21 = (r20 and 1.0 or 0.0)
			r20 = fma(r15, 0, 1)
			r15 = (r3 + (-0.18000000715255737))
			r22 = (r14 > 0.0)
			r14 = (r22 and 1.0 or 0.0)
			r22 = (0.0 - r12)
			r12 = (r22 + r8)
			r22 = (r10 < 0.0)
			r8 = (r22 and 1.0 or 0.0)
			r22 = (r10 > 0.0)
			r10 = (r22 and 1.0 or 0.0)
			r22 = fma(r15, 0, 1)
			r23 = (0.0 - r21)
			r21 = (r23 + r14)
			r23 = fma(r15, (-0.60975610287965309), 1)
			r14 = fma(r15, 0, 1)
			r15 = (0.0 - r8)
			r8 = (r15 + r10)
			r10 = (r3 >= 0)
			r15 = (r10 and 1.0 or 0.0)
			r10 = (r3 >= 0.090000003576278687)
			r24 = (r10 and 1.0 or 0.0)
			r10 = (r7 * 0)
			r7 = (r21 * 0)
			r21 = fma(r15, (-0.40000000596046448), 0.40000000596046448)
			r25 = fma(r15, (-1), 1)
			r26 = fma(r15, (-1), 1)
			r27 = (0.0 - r24)
			r28 = fma(r15, r27, r15)
			r27 = fma(r16, 2.0, 0)
			r16 = fma(r5, 2.0, 0)
			r5 = fma(r10, 2.0, 0)
			r10 = (r3 >= 0.18000000715255737)
			r15 = (r10 and 1.0 or 0.0)
			r10 = fma(r6, r28, r25)
			r25 = fma(r19, r28, r21)
			r21 = fma(r20, r28, r26)
			r20 = A.InitRotateAttr[1]
			r28 = A.InitRotateAttr[2]
			r26 = A.InitRotateAttr[3]
			r19 = (r8 * 0)
			r8 = A.ScaleAttr[2]
			r6 = (0.0 - r15)
			r29 = fma(r24, r6, r24)
			r24 = (r12 * 0)
			r12 = A.ScaleAttr[4]
			r6 = (r3 >= 1)
			r3 = (r6 and 1.0 or 0.0)
			r6 = fma(r2, r29, r10)
			r2 = fma(r17, r29, r25)
			r17 = A.ScaleAttr[3]
			r25 = fma(r18, r29, r21)
			r29 = (0.0 - r3)
			r18 = fma(r15, r29, r15)
			r29 = (r27 * r7)
			r15 = (r5 * r24)
			r21 = fma(r22, r18, r6)
			r22 = fma(r23, r18, r2)
			r23 = fma(r14, r18, r25)
			r18 = A.LocalVecAttr[1]
			r25 = A.LocalVecAttr[2]
			r14 = A.LocalVecAttr[3]
			r2 = fma(r29, (-2.0), r27)
			r29 = A.LocalPosAttr[1]
			r27 = A.LocalPosAttr[2]
			r6 = A.LocalPosAttr[3]
			r10 = (r1 + D[2][4])
			r30 = (r16 * r19)
			r31 = (r24 * r26)
			r24 = (r19 * r28)
			r19 = (r7 * r20)
			r7 = fma(r15, (-2.0), r5)
			r15 = (r10 * r10)
			r5 = fma(r30, (-2.0), r16)
			r16 = fma(r31, (-2.0), r26)
			r26 = fma(r24, (-2.0), r28)
			r24 = fma(r3, 0.5, r22)
			r22 = fma(r19, (-2.0), r20)
			r20 = (r15 * 0)
			r15 = fma(r3, 1, r21)
			r21 = fma(r3, 1, r23)
			r23 = (r4 + (-0.5))
			r4 = (r9 + (-0.5))
			r9 = (r11 + (-0.5))
			r11 = (r20 * 0.5)
			r3 = (r11 * (-1))
			r11 = (r20 * 0.5)
			r19 = (r11 * 0)
			r11 = (r20 * 0.5)
			r20 = (r11 * 0)
			r11 = fma(r4, 0, r26)
			r4 = fma(r23, 0, r22)
			r23 = fma(r9, 0, r16)
			r16 = (r13 * r15)
			r15 = fma(r10, r25, r3)
			r3 = fma(r10, r14, r19)
			r19 = fma(r5, r1, r11)
			r5 = fma(r2, r1, r4)
			r4 = fma(r7, r1, r23)
			K[20] = (r16 * D[3][2])
			r16 = fma(r10, r18, r20)
			r10 = (r24 * r8)
			r8 = fma(r15, r12, r27)
			r15 = fma(r3, r12, r6)
			r3 = (r21 * r17)
			r21 = cos(r4)
			r17 = sin(r4)
			r4 = fma(r16, r12, r29)
			r12 = sin(r5)
			K[9] = (r10 * D[3][3])
			r10 = cos(r5)
			K[27] = (r3 * D[3][4])
			r3 = cos(r19)
			r5 = sin(r19)
			r19 = (r4 * D[6][1])
			r29 = (r4 * D[4][1])
			r16 = (r4 * D[5][1])
			r4 = fma(r8, D[6][2], r19)
			r19 = fma(r8, D[4][2], r29)
			K[23] = (r21 * r12)
			K[30] = (r21 * r10)
			r29 = (r12 * r3)
			r6 = (r3 * r10)
			r27 = (r12 * r5)
			K[28] = (r21 * r5)
			r12 = (r5 * r10)
			r10 = fma(r8, D[5][2], r16)
			K[7] = (r21 * r3)
			K[8] = (0.0 - r17)
			r3 = fma(r15, D[6][3], r4)
			r4 = fma(r15, D[4][3], r19)
			r19 = (0.0 - r12)
			K[10] = fma(r17, r29, r19)
			r19 = (0.0 - r29)
			K[29] = fma(r17, r12, r19)
			r12 = fma(r15, D[5][3], r10)
			K[13] = fma(r17, r6, r27)
			K[11] = fma(r17, r27, r6)
			K[21] = (r4 + D[4][4])
			K[19] = (r12 + D[5][4])
			K[18] = (r3 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12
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
			r3 = 1
			r2 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[20] * r8)
			r8 = (K[9] * r5)
			r5 = (K[27] * r7)
			r7 = (r8 * K[8])
			r9 = (r8 * K[30])
			r10 = fma(r6, K[7], r7)
			r7 = (0.0 * r8)
			r11 = (r8 * K[23])
			r8 = fma(r6, K[13], r9)
			r9 = fma(K[28], r5, r10)
			r10 = fma(0.0, r6, r7)
			r7 = fma(r6, K[10], r11)
			r11 = fma(K[29], r5, r8)
			r8 = (0.0 + r9)
			r9 = fma(K[11], r5, r7)
			r7 = (0.0 + r11)
			r11 = (r8 * K[16])
			r6 = fma(0.0, r5, r10)
			r10 = (0.0 + r9)
			r9 = (r8 * K[12])
			r5 = fma(r7, K[17], r11)
			r11 = (r6 + 1.0)
			r6 = (r8 * K[24])
			r8 = fma(r7, K[14], r9)
			r9 = fma(r10, K[26], r5)
			r5 = fma(r7, K[22], r6)
			r7 = fma(r10, K[25], r8)
			r8 = fma(K[21], r11, r9)
			r9 = fma(r10, K[15], r5)
			r5 = fma(K[19], r11, r7)
			r7 = (r8 * W[10][1])
			r10 = (r8 * W[11][1])
			r6 = (r8 * W[8][1])
			r12 = (r8 * W[9][1])
			r8 = fma(K[18], r11, r9)
			r9 = fma(r5, W[10][2], r7)
			r7 = fma(r5, W[11][2], r10)
			r10 = fma(r5, W[8][2], r6)
			r6 = fma(r5, W[9][2], r12)
			r12 = fma(r8, W[10][3], r9)
			r9 = fma(r8, W[11][3], r7)
			r7 = fma(r8, W[8][3], r10)
			r10 = fma(r8, W[9][3], r6)
			r6 = (r12 + W[10][4])
			r12 = (r9 + W[11][4])
			r9 = (r7 + W[8][4])
			r7 = (r10 + W[9][4])
			r4 = r9
			r2 = r7
			r1 = r6
			r3 = r12
		end
	end
	return r4, r2, r1, r3
end
return {pre = pre, vert = vert}

