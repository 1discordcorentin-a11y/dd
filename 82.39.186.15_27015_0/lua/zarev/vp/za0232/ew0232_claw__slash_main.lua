-- oink.industries
-- lua source: lua/zarev/vp/za0232/ew0232_claw__slash_main.lua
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
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = sqrt(r2)
			r8 = fma(D[9][3], D[9][3], r7)
			r7 = mn(0.0, r4)
			r9 = sqrt(r8)
			r10 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r10)
			r11 = (r7 + (-0.0))
			r7 = clamp(r11, 0.0, 1.0)
			r11 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r12 = (r9 > 0.0)
			r9 = (r5 > 0.0)
			if r11 then
				r5 = rsq(r2)
				r2 = r5
			else
				r2 = 0
			end
			r5 = r2
			if (not r11) then
				r5 = 0
			end
			K[14] = r5
			if r12 then
				r2 = rsq(r8)
				r8 = r2
			else
				r8 = 0
			end
			r2 = r8
			if r9 then
				r13 = rsq(r10)
				r10 = r13
			else
				r10 = 0
			end
			r13 = r10
			if r11 then
				r10 = (r5 * D[8][1])
				K[22] = r10
			else
				K[22] = 0
			end
			if r11 then
				r10 = (r5 * D[9][1])
				K[17] = r10
			else
				K[17] = 0
			end
			if r12 then
				r10 = (r8 * D[8][2])
				r14 = r10
			else
				r14 = 0
			end
			K[15] = r14
			if r12 then
				r14 = (r8 * D[9][2])
				r10 = r14
			else
				r10 = 0
			end
			r14 = (r7 + r6)
			K[26] = r10
			if r11 then
				r11 = (r5 * D[10][1])
				K[14] = r11
			end
			if r12 then
				r11 = (r8 * D[10][2])
				r2 = r11
			end
			K[24] = r2
			if (not r12) then
				K[24] = 0
			end
			if (not r12) then
				K[26] = 0
			end
			if (not r12) then
				K[15] = 0
			end
			if (not r9) then
				r13 = 0
			end
			K[20] = r13
			if r9 then
				r12 = (r13 * D[8][3])
				r2 = r12
			else
				r2 = 0
			end
			K[10] = r2
			if r9 then
				r2 = (r13 * D[9][3])
				K[21] = r2
			else
				K[21] = 0
			end
			if r9 then
				r2 = (r13 * D[10][3])
				K[20] = r2
			end
			if (not r9) then
				K[10] = 0
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r2 = A.RandomAttr[3]
			r13 = (r4 + r9)
			r12 = (r9 + r2)
			r11 = (r4 + r2)
			r8 = fma(r13, 0.5, (-0.5))
			r13 = fma(r12, 0.5, (-0.5))
			r12 = fma(r11, 0.5, (-0.5))
			r11 = (r4 * 2.0)
			r5 = (r9 * 2.0)
			r10 = floor(r11)
			r11 = floor(r5)
			r5 = (r2 * 2.0)
			r7 = (r10 < 0.0)
			r6 = (r7 and 1.0 or 0.0)
			r7 = floor(r5)
			r5 = (r10 > 0.0)
			r10 = (r5 and 1.0 or 0.0)
			r5 = (r3 + 0)
			r15 = (r3 + (-0.090000003576278687))
			r16 = (0.0 - r6)
			r6 = (r16 + r10)
			r10 = fma(r5, 0, 1)
			r16 = (r11 < 0.0)
			r17 = (r16 and 1.0 or 0.0)
			r16 = fma(r5, 4.8888883369940519, 0.40000000596046448)
			r18 = fma(r5, 0, 1)
			r5 = (r3 + (-0.18000000715255737))
			r19 = (r11 > 0.0)
			r11 = (r19 and 1.0 or 0.0)
			r19 = fma(0, r15, 1)
			r20 = fma(1.7777779985357127, r15, 0.8399999737739563)
			r21 = fma(0, r15, 1)
			r15 = (r7 < 0.0)
			r22 = (r15 and 1.0 or 0.0)
			r15 = fma(r5, 0, 1)
			r23 = (r7 > 0.0)
			r7 = (r23 and 1.0 or 0.0)
			r23 = fma(r5, (-0.60975610287965309), 1)
			r24 = (0.0 - r17)
			r17 = (r24 + r11)
			r24 = fma(r5, 0, 1)
			r5 = (r3 >= 0)
			r11 = (r5 and 1.0 or 0.0)
			r5 = (0.0 - r22)
			r22 = (r5 + r7)
			r7 = (r3 >= 0.090000003576278687)
			r5 = (r7 and 1.0 or 0.0)
			r7 = (r12 * 0)
			r12 = fma(r11, (-1), 1)
			r25 = (r8 * 0)
			r8 = (0.0 - r5)
			r26 = fma(r11, r8, r11)
			r8 = fma(r11, (-0.40000000596046448), 0.40000000596046448)
			r27 = (r13 * 0)
			r13 = fma(r11, (-1), 1)
			r11 = (r17 * 0)
			r17 = A.ScaleAttr[2]
			r28 = A.ScaleAttr[4]
			r29 = fma(r27, 2.0, 0)
			r27 = (r3 >= 0.18000000715255737)
			r30 = (r27 and 1.0 or 0.0)
			r27 = fma(r16, r26, r8)
			r8 = (r3 >= 1)
			r3 = (r8 and 1.0 or 0.0)
			r8 = fma(r25, 2.0, 0)
			r25 = fma(r7, 2.0, 0)
			r7 = (0.0 - r30)
			r16 = fma(r5, r7, r5)
			r5 = fma(r10, r26, r12)
			r10 = fma(r18, r26, r13)
			r18 = A.InitRotateAttr[1]
			r26 = A.InitRotateAttr[2]
			r13 = A.InitRotateAttr[3]
			r12 = (0.0 - r3)
			r7 = fma(r30, r12, r30)
			r12 = (r22 * 0)
			r22 = fma(r19, r16, r5)
			r5 = fma(r20, r16, r27)
			r27 = A.ScaleAttr[3]
			r20 = fma(r21, r16, r10)
			r21 = (r8 * r11)
			r10 = (r6 * 0)
			r6 = fma(r15, r7, r22)
			r22 = A.LocalVecAttr[1]
			r15 = A.LocalVecAttr[2]
			r16 = A.LocalVecAttr[3]
			r19 = fma(r23, r7, r5)
			r23 = fma(r24, r7, r20)
			r20 = A.LocalPosAttr[1]
			r24 = A.LocalPosAttr[2]
			r7 = A.LocalPosAttr[3]
			r5 = fma(r21, (-2.0), r8)
			r21 = (r1 + D[2][4])
			r8 = (r29 * r12)
			r30 = (r25 * r10)
			r31 = (r11 * r18)
			r11 = (r21 * r21)
			r32 = (r12 * r26)
			r12 = (r10 * r13)
			r10 = fma(r8, (-2.0), r29)
			r8 = fma(r30, (-2.0), r25)
			r25 = fma(r31, (-2.0), r18)
			r31 = (r11 * 0)
			r11 = fma(r32, (-2.0), r26)
			r26 = fma(r3, 1, r6)
			r6 = fma(r3, 0.5, r19)
			r19 = fma(r12, (-2.0), r13)
			r13 = fma(r3, 1, r23)
			r23 = (r4 + (-0.5))
			r4 = (r9 + (-0.5))
			r9 = (r2 + (-0.5))
			r2 = (r31 * 0.5)
			r3 = (r2 * (-1))
			r2 = (r31 * 0.5)
			r12 = (r2 * 0)
			r2 = (r31 * 0.5)
			r31 = (r2 * 0)
			r2 = fma(r4, 0, r11)
			r4 = fma(r21, r22, r31)
			r22 = fma(r23, 0, r25)
			r23 = fma(r9, 0, r19)
			r19 = (r14 * r26)
			r14 = fma(r21, r15, r3)
			r3 = fma(r21, r16, r12)
			r12 = (r6 * r17)
			r6 = fma(r4, r28, r20)
			r4 = fma(r10, r1, r2)
			r10 = fma(r5, r1, r22)
			r22 = fma(r8, r1, r23)
			K[8] = (r19 * D[3][2])
			r19 = fma(r14, r28, r24)
			r14 = fma(r3, r28, r7)
			K[12] = (r12 * D[3][3])
			r12 = (r6 * D[6][1])
			r28 = (r6 * D[4][1])
			r3 = (r6 * D[5][1])
			r6 = cos(r22)
			r7 = (r13 * r27)
			r13 = sin(r10)
			r27 = cos(r10)
			r10 = fma(r19, D[6][2], r12)
			r12 = cos(r4)
			r24 = fma(r19, D[4][2], r28)
			r28 = sin(r4)
			r4 = sin(r22)
			K[19] = (r7 * D[3][4])
			r7 = fma(r19, D[5][2], r3)
			r3 = fma(r14, D[6][3], r10)
			r10 = fma(r14, D[4][3], r24)
			K[18] = (r6 * r13)
			r24 = fma(r14, D[5][3], r7)
			r14 = (r13 * r12)
			r7 = (r13 * r28)
			K[7] = (r6 * r28)
			r13 = (r28 * r27)
			K[25] = (r6 * r27)
			r28 = (r12 * r27)
			K[27] = (r6 * r12)
			K[28] = (0.0 - r4)
			r6 = (0.0 - r13)
			K[13] = fma(r4, r14, r6)
			r6 = (0.0 - r14)
			K[29] = fma(r4, r13, r6)
			K[11] = fma(r4, r28, r7)
			K[16] = fma(r4, r7, r28)
			K[23] = (r10 + D[4][4])
			K[30] = (r24 + D[5][4])
			K[9] = (r3 + D[6][4])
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
			r2 = 0
			r3 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[8] * r8)
			r8 = (K[12] * r5)
			r5 = (K[19] * r7)
			r7 = (r8 * K[28])
			r9 = (r8 * K[25])
			r10 = fma(r6, K[27], r7)
			r7 = (0.0 * r8)
			r11 = (r8 * K[18])
			r8 = fma(r6, K[11], r9)
			r9 = fma(K[7], r5, r10)
			r10 = fma(0.0, r6, r7)
			r7 = fma(r6, K[13], r11)
			r11 = fma(K[29], r5, r8)
			r8 = (0.0 + r9)
			r9 = fma(K[16], r5, r7)
			r7 = fma(0.0, r5, r10)
			r5 = (0.0 + r11)
			r11 = (r8 * K[22])
			r10 = (0.0 + r9)
			r9 = (r8 * K[17])
			r6 = fma(r5, K[15], r11)
			r11 = (r8 * K[14])
			r8 = (r7 + 1.0)
			r7 = fma(r5, K[26], r9)
			r9 = fma(r10, K[10], r6)
			r6 = fma(r5, K[24], r11)
			r5 = fma(r10, K[21], r7)
			r7 = fma(K[23], r8, r9)
			r9 = fma(r10, K[20], r6)
			r6 = fma(K[30], r8, r5)
			r5 = (r7 * W[11][1])
			r10 = (r7 * W[10][1])
			r11 = (r7 * W[9][1])
			r12 = (r7 * W[8][1])
			r7 = fma(K[9], r8, r9)
			r8 = fma(r6, W[11][2], r5)
			r5 = fma(r6, W[10][2], r10)
			r10 = fma(r6, W[9][2], r11)
			r11 = fma(r6, W[8][2], r12)
			r12 = fma(r7, W[11][3], r8)
			r8 = fma(r7, W[10][3], r5)
			r5 = fma(r7, W[9][3], r10)
			r10 = fma(r7, W[8][3], r11)
			r7 = (r12 + W[11][4])
			r12 = (r8 + W[10][4])
			r8 = (r5 + W[9][4])
			r5 = (r10 + W[8][4])
			r2 = r5
			r4 = r8
			r1 = r12
			r3 = r7
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

