-- oink.industries
-- lua source: lua/zarev/vp/za0163/ew0163_claw__slash_main.lua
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
			r4 = (D[8][1] * D[8][1])
			r2 = (D[9][1] * D[9][1])
			r5 = fma(D[8][2], D[8][2], r4)
			r4 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[10][2], D[10][2], r4)
			r4 = A.RandomAttr[1]
			r7 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r7)
			r8 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r5)
			r9 = A.ScaleAttr[1]
			r10 = sqrt(r8)
			r11 = (r6 > 0.0)
			r6 = (r2 > 0.0)
			r2 = (r10 > 0.0)
			r10 = r9
			if r11 then
				r12 = rsq(r7)
				r7 = r12
			else
				r7 = 0
			end
			r12 = mn(0.0, r4)
			r13 = r7
			if r6 then
				r7 = rsq(r5)
				r5 = r7
			else
				r5 = 0
			end
			r7 = r5
			if (not r11) then
				r13 = 0
			end
			K[30] = r13
			if r2 then
				r14 = rsq(r8)
				r8 = r14
			else
				r8 = 0
			end
			r14 = (r12 + (-0.0))
			r12 = clamp(r14, 0.0, 1.0)
			r14 = r8
			if r11 then
				r15 = (r13 * D[9][1])
				K[24] = r15
			else
				K[24] = 0
			end
			if r6 then
				r15 = (r5 * D[8][2])
				r16 = r15
			else
				r16 = 0
			end
			K[27] = r16
			if r6 then
				r16 = (r5 * D[9][2])
				r15 = r16
			else
				r15 = 0
			end
			K[23] = r15
			if r6 then
				r15 = (r5 * D[10][2])
				r7 = r15
			end
			K[18] = r7
			if (not r6) then
				K[18] = 0
			end
			r7 = (r12 + r9)
			if r11 then
				r12 = (r13 * D[8][1])
				r10 = r12
			end
			K[15] = r10
			if r11 then
				r10 = (r13 * D[10][1])
				K[30] = r10
			end
			if (not r11) then
				K[15] = 0
			end
			if (not r6) then
				K[23] = 0
			end
			if (not r6) then
				K[27] = 0
			end
			if r2 then
				r6 = (r8 * D[8][3])
				r11 = r6
			else
				r11 = 0
			end
			K[20] = r11
			if r2 then
				r11 = (r8 * D[9][3])
				r6 = r11
			else
				r6 = 0
			end
			K[19] = r6
			if r2 then
				r6 = (r8 * D[10][3])
				r14 = r6
			end
			K[14] = r14
			if (not r2) then
				K[14] = 0
			end
			if (not r2) then
				K[19] = 0
			end
			if (not r2) then
				K[20] = 0
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.RandomAttr[2]
			r14 = A.RandomAttr[3]
			r6 = (r4 * 2.0)
			r8 = floor(r6)
			r6 = (r4 + r2)
			r11 = (r2 + r14)
			r10 = (r4 + r14)
			r13 = fma(r6, 0.5, (-0.5))
			r6 = fma(r11, 0.5, (-0.5))
			r11 = fma(r10, 0.5, (-0.5))
			r10 = (r2 * 2.0)
			r12 = floor(r10)
			r10 = (r14 * 2.0)
			r9 = floor(r10)
			r10 = (r8 < 0.0)
			r15 = (r10 and 1.0 or 0.0)
			r10 = (r3 + 0)
			r5 = (r8 > 0.0)
			r8 = (r5 and 1.0 or 0.0)
			r5 = (r3 + (-0.090000003576278687))
			r16 = (r3 + (-0.18000000715255737))
			r17 = (0.0 - r15)
			r15 = (r17 + r8)
			r8 = (r12 < 0.0)
			r17 = (r8 and 1.0 or 0.0)
			r8 = fma(r10, 0, 1)
			r18 = (r12 > 0.0)
			r12 = (r18 and 1.0 or 0.0)
			r18 = fma(r10, 4.8888883369940519, 0.40000000596046448)
			r19 = fma(r10, 0, 1)
			r10 = fma(0, r5, 1)
			r20 = fma(1.7777779985357127, r5, 0.8399999737739563)
			r21 = fma(0, r5, 1)
			r5 = (r9 < 0.0)
			r22 = (r5 and 1.0 or 0.0)
			r5 = fma(r16, (-0.60975610287965309), 1)
			r23 = (r9 > 0.0)
			r9 = (r23 and 1.0 or 0.0)
			r23 = (r3 >= 0)
			r24 = (r23 and 1.0 or 0.0)
			r23 = (0.0 - r17)
			r17 = (r23 + r12)
			r12 = (r3 >= 0.090000003576278687)
			r23 = (r12 and 1.0 or 0.0)
			r12 = (0.0 - r22)
			r22 = (r12 + r9)
			r12 = fma(r24, (-0.40000000596046448), 0.40000000596046448)
			r9 = fma(r16, 0, 1)
			r25 = (r11 * 0)
			r11 = fma(r16, 0, 1)
			r16 = fma(r24, (-1), 1)
			r26 = (0.0 - r23)
			r27 = fma(r24, r26, r24)
			r26 = (r13 * 0)
			r13 = fma(r24, (-1), 1)
			r24 = (r3 >= 0.18000000715255737)
			r28 = (r24 and 1.0 or 0.0)
			r24 = fma(r8, r27, r16)
			r8 = fma(r18, r27, r12)
			r18 = (r6 * 0)
			r6 = fma(r19, r27, r13)
			r27 = A.ScaleAttr[3]
			r19 = (0.0 - r28)
			r13 = fma(r23, r19, r23)
			r23 = A.InitRotateAttr[1]
			r19 = A.InitRotateAttr[2]
			r12 = A.InitRotateAttr[3]
			r16 = fma(r26, 2.0, 0)
			r26 = (r3 >= 1)
			r3 = (r26 and 1.0 or 0.0)
			r26 = A.ScaleAttr[2]
			r29 = (r17 * 0)
			r17 = fma(r18, 2.0, 0)
			r18 = (r15 * 0)
			r15 = fma(r10, r13, r24)
			r10 = fma(r20, r13, r8)
			r8 = (0.0 - r3)
			r20 = fma(r28, r8, r28)
			r28 = fma(r21, r13, r6)
			r6 = (r16 * r29)
			r21 = (r22 * 0)
			r22 = A.ScaleAttr[4]
			r13 = fma(r25, 2.0, 0)
			r25 = fma(r9, r20, r15)
			r9 = fma(r5, r20, r10)
			r5 = fma(r11, r20, r28)
			r11 = A.LocalVecAttr[1]
			r28 = A.LocalVecAttr[2]
			r20 = A.LocalVecAttr[3]
			r10 = fma(r6, (-2.0), r16)
			r6 = A.LocalPosAttr[1]
			r16 = A.LocalPosAttr[2]
			r15 = A.LocalPosAttr[3]
			r8 = (r1 + D[2][4])
			r24 = (r17 * r21)
			r30 = (r21 * r19)
			r21 = (r13 * r18)
			r31 = (r29 * r23)
			r29 = (r18 * r12)
			r18 = (r8 * r8)
			r32 = fma(r24, (-2.0), r17)
			r24 = fma(r30, (-2.0), r19)
			r30 = fma(r21, (-2.0), r13)
			r13 = fma(r31, (-2.0), r23)
			r31 = fma(r3, 1, r25)
			r25 = (r18 * 0)
			r18 = fma(r3, 0.5, r9)
			r9 = fma(r3, 1, r5)
			r5 = fma(r29, (-2.0), r12)
			r12 = (r4 + (-0.5))
			r4 = (r2 + (-0.5))
			r2 = (r14 + (-0.5))
			r14 = (r25 * 0.5)
			r29 = (r14 * (-1))
			r14 = (r25 * 0.5)
			r3 = (r14 * 0)
			r14 = (r25 * 0.5)
			r25 = (r14 * 0)
			r14 = fma(r4, 0, r24)
			r4 = fma(r12, 0, r13)
			r12 = fma(r2, 0, r5)
			r5 = fma(r8, r11, r25)
			r25 = (r7 * r31)
			r7 = fma(r8, r28, r29)
			r29 = (r18 * r26)
			r18 = (r9 * r27)
			r9 = fma(r8, r20, r3)
			r3 = fma(r32, r1, r14)
			r32 = fma(r10, r1, r4)
			r4 = fma(r30, r1, r12)
			r12 = fma(r5, r22, r6)
			K[8] = (r25 * D[3][2])
			K[22] = (r29 * D[3][3])
			K[26] = (r18 * D[3][4])
			r18 = fma(r7, r22, r16)
			r16 = fma(r9, r22, r15)
			r15 = (r12 * D[6][1])
			r22 = cos(r4)
			r9 = cos(r32)
			r7 = sin(r32)
			r32 = (r12 * D[4][1])
			r29 = cos(r3)
			r25 = fma(r18, D[6][2], r15)
			r15 = sin(r3)
			r3 = (r12 * D[5][1])
			r12 = sin(r4)
			r4 = fma(r18, D[4][2], r32)
			r32 = fma(r16, D[6][3], r25)
			r25 = fma(r18, D[5][2], r3)
			K[17] = (r22 * r7)
			r18 = fma(r16, D[4][3], r4)
			r4 = (r7 * r29)
			r3 = (r7 * r15)
			K[29] = (r22 * r15)
			r7 = (r15 * r9)
			K[7] = (r22 * r9)
			r15 = (r29 * r9)
			K[25] = (r22 * r29)
			r29 = fma(r16, D[5][3], r25)
			K[28] = (0.0 - r12)
			r16 = (0.0 - r7)
			K[10] = fma(r12, r4, r16)
			r16 = (0.0 - r4)
			K[13] = fma(r12, r7, r16)
			K[12] = fma(r12, r15, r3)
			K[11] = fma(r12, r3, r15)
			K[21] = (r18 + D[4][4])
			K[16] = (r29 + D[5][4])
			K[9] = (r32 + D[6][4])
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
			r6 = (K[8] * r8)
			r8 = (K[22] * r5)
			r5 = (K[26] * r7)
			r7 = (r8 * K[28])
			r9 = (r8 * K[7])
			r10 = fma(r6, K[25], r7)
			r7 = (0.0 * r8)
			r11 = (r8 * K[17])
			r8 = fma(r6, K[12], r9)
			r9 = fma(K[29], r5, r10)
			r10 = fma(0.0, r6, r7)
			r7 = fma(r6, K[10], r11)
			r6 = fma(K[13], r5, r8)
			r8 = (0.0 + r9)
			r9 = fma(K[11], r5, r7)
			r7 = fma(0.0, r5, r10)
			r5 = (0.0 + r6)
			r6 = (r8 * K[15])
			r10 = (0.0 + r9)
			r9 = (r8 * K[24])
			r11 = fma(r5, K[27], r6)
			r6 = (r7 + 1.0)
			r7 = (r8 * K[30])
			r8 = fma(r5, K[23], r9)
			r9 = fma(r10, K[20], r11)
			r11 = fma(r5, K[18], r7)
			r7 = fma(r10, K[19], r8)
			r8 = fma(K[21], r6, r9)
			r9 = fma(r10, K[14], r11)
			r11 = fma(K[16], r6, r7)
			r7 = (r8 * W[11][1])
			r10 = (r8 * W[10][1])
			r5 = (r8 * W[9][1])
			r12 = (r8 * W[8][1])
			r8 = fma(K[9], r6, r9)
			r9 = fma(r11, W[11][2], r7)
			r7 = fma(r11, W[10][2], r10)
			r10 = fma(r11, W[9][2], r5)
			r5 = fma(r11, W[8][2], r12)
			r12 = fma(r8, W[11][3], r9)
			r9 = fma(r8, W[10][3], r7)
			r7 = fma(r8, W[9][3], r10)
			r10 = fma(r8, W[8][3], r5)
			r5 = (r12 + W[11][4])
			r12 = (r9 + W[10][4])
			r9 = (r7 + W[9][4])
			r7 = (r10 + W[8][4])
			r3 = r7
			r4 = r9
			r1 = r12
			r2 = r5
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

