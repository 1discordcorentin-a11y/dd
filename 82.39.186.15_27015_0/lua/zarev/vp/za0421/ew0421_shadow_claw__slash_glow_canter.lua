-- oink.industries
-- lua source: lua/zarev/vp/za0421/ew0421_shadow_claw__slash_glow_canter.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29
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
			r9 = sqrt(r8)
			r10 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r11 = (r2 > 0.0)
			r2 = (r9 > 0.0)
			r9 = mn(0.0, r4)
			if r10 then
				r12 = rsq(r7)
				r7 = r12
			else
				r7 = 0
			end
			r12 = r7
			if (not r10) then
				r12 = 0
			end
			K[27] = r12
			if r11 then
				r7 = rsq(r5)
				r5 = r7
			else
				r5 = 0
			end
			r7 = r5
			if r2 then
				r5 = rsq(r8)
				r8 = r5
			else
				r8 = 0
			end
			r5 = r8
			r8 = (r9 + (-0.0))
			r9 = clamp(r8, 0.0, 1.0)
			if (not r11) then
				r7 = 0
			end
			K[12] = r7
			if (not r2) then
				r5 = 0
			end
			K[10] = r5
			r8 = (r9 + r6)
			if r10 then
				r6 = (r12 * D[8][1])
				K[29] = r6
			else
				K[29] = 0
			end
			if r10 then
				r6 = (r12 * D[9][1])
				K[28] = r6
			else
				K[28] = 0
			end
			if r11 then
				r6 = (r7 * D[8][2])
				K[23] = r6
			else
				K[23] = 0
			end
			if r11 then
				r6 = (r7 * D[9][2])
				K[7] = r6
			else
				K[7] = 0
			end
			if r2 then
				r6 = (r5 * D[8][3])
				r9 = r6
			else
				r9 = 0
			end
			K[22] = r9
			if r2 then
				r9 = (r5 * D[9][3])
				K[14] = r9
			else
				K[14] = 0
			end
			if r10 then
				r10 = (r12 * D[10][1])
				K[27] = r10
			end
			if r11 then
				r11 = (r7 * D[10][2])
				K[12] = r11
			end
			if r2 then
				r11 = (r5 * D[10][3])
				K[10] = r11
			end
			if (not r2) then
				K[22] = 0
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.RandomAttr[2]
			r11 = A.RandomAttr[3]
			r5 = (r4 * 2.0)
			r7 = (r4 + r2)
			r10 = (r2 + r11)
			r12 = (r4 + r11)
			r9 = fma(r7, 0.5, (-0.5))
			r7 = floor(r5)
			r5 = fma(r10, 0.5, (-0.5))
			r10 = fma(r12, 0.5, (-0.5))
			r12 = (r3 + (-0.090000003576278687))
			r6 = fma(r12, 1.7777779985357127, 0.8399999737739563)
			r13 = (r3 >= 0)
			r14 = (r13 and 1.0 or 0.0)
			r13 = (r9 * 0)
			r9 = (r5 * 0)
			r5 = (r10 * 0)
			r10 = fma(r12, 0, 1)
			r15 = fma(r12, 0, 1)
			r12 = (r7 < 0.0)
			r16 = (r12 and 1.0 or 0.0)
			r12 = (r2 * 2.0)
			r17 = floor(r12)
			r12 = (r11 * 2.0)
			r18 = fma(r14, (-1), 1)
			r19 = floor(r12)
			r12 = (r7 > 0.0)
			r7 = (r12 and 1.0 or 0.0)
			r12 = (r3 + 0)
			r20 = fma(r14, (-1), 1)
			r21 = (0.0 - r16)
			r16 = (r21 + r7)
			r21 = fma(r12, 0, 1)
			r7 = (r19 < 0.0)
			r22 = (r7 and 1.0 or 0.0)
			r7 = fma(r12, 4.8888883369940519, 0.40000000596046448)
			r23 = fma(r12, 0, 1)
			r12 = (r3 + (-0.18000000715255737))
			r24 = (r19 > 0.0)
			r19 = (r24 and 1.0 or 0.0)
			r24 = (r17 < 0.0)
			r25 = (r24 and 1.0 or 0.0)
			r24 = (r17 > 0.0)
			r17 = (r24 and 1.0 or 0.0)
			r24 = (0.0 - r22)
			r22 = (r24 + r19)
			r24 = fma(0, r12, 1)
			r19 = fma((-0.60975610287965309), r12, 1)
			r26 = fma(0, r12, 1)
			r12 = (r3 >= 0.090000003576278687)
			r27 = (r12 and 1.0 or 0.0)
			r12 = (0.0 - r25)
			r25 = (r12 + r17)
			r17 = fma(r14, (-0.40000000596046448), 0.40000000596046448)
			r12 = (0.0 - r27)
			r28 = fma(r14, r12, r14)
			r14 = (r16 * 0)
			r16 = (r3 >= 0.18000000715255737)
			r12 = (r16 and 1.0 or 0.0)
			r16 = (r25 * 0)
			r25 = fma(r13, 2.0, 0)
			r13 = fma(r9, 2.0, 0)
			r9 = fma(r21, r28, r18)
			r18 = fma(r7, r28, r17)
			r7 = fma(r23, r28, r20)
			r23 = A.InitRotateAttr[1]
			r20 = A.InitRotateAttr[2]
			r28 = A.InitRotateAttr[3]
			r17 = fma(r5, 2.0, 0)
			r5 = (0.0 - r12)
			r21 = fma(r27, r5, r27)
			r27 = (r22 * 0)
			r22 = (r3 >= 1)
			r3 = (r22 and 1.0 or 0.0)
			r22 = (r25 * r16)
			r5 = fma(r6, r21, r18)
			r6 = A.ScaleAttr[2]
			r18 = fma(r10, r21, r9)
			r10 = (0.0 - r3)
			r9 = fma(r12, r10, r12)
			r12 = fma(r15, r21, r7)
			r15 = A.ScaleAttr[3]
			r21 = fma(r19, r9, r5)
			r19 = A.ScaleAttr[4]
			r5 = fma(r22, (-2.0), r25)
			r25 = fma(r24, r9, r18)
			r18 = A.LocalVecAttr[1]
			r24 = A.LocalVecAttr[2]
			r22 = A.LocalVecAttr[3]
			r7 = (r1 + D[2][4])
			r10 = fma(r26, r9, r12)
			r12 = (r17 * r14)
			r9 = (r13 * r27)
			r26 = (r27 * r20)
			r27 = (r14 * r28)
			r14 = (r7 * r7)
			r29 = (r16 * r23)
			r16 = fma(r12, (-2.0), r17)
			r17 = fma(r9, (-2.0), r13)
			r13 = fma(r26, (-2.0), r20)
			r20 = fma(r27, (-2.0), r28)
			r28 = (r14 * 0)
			r14 = fma(r3, 1, r25)
			r25 = fma(r3, 1, r10)
			r10 = fma(r29, (-2.0), r23)
			r23 = fma(r3, 0.5, r21)
			r3 = (r4 + (-0.5))
			r4 = (r28 * 0.5)
			r21 = (r4 * (-1))
			r4 = (r28 * 0.5)
			r29 = (r4 * 0)
			r4 = (r11 + (-0.5))
			r11 = (r2 + (-0.5))
			r2 = (r28 * 0.5)
			r28 = (r2 * 0)
			r2 = fma(r4, 0, r20)
			r20 = A.LocalPosAttr[1]
			r4 = A.LocalPosAttr[2]
			r27 = A.LocalPosAttr[3]
			r26 = fma(r3, 0, r10)
			r10 = fma(r11, 0, r13)
			r13 = (r8 * r14)
			r14 = (r23 * r6)
			r6 = fma(r7, r24, r21)
			r21 = fma(r16, r1, r2)
			r2 = fma(r5, r1, r26)
			r5 = fma(r17, r1, r10)
			r17 = fma(r7, r22, r29)
			r22 = fma(r7, r18, r28)
			r28 = (r25 * r15)
			K[9] = (r13 * D[3][2])
			K[8] = (r14 * D[3][3])
			r14 = cos(r21)
			r13 = sin(r21)
			K[24] = (r28 * D[3][4])
			r28 = cos(r2)
			r21 = sin(r2)
			r2 = cos(r5)
			r15 = sin(r5)
			r5 = fma(r22, r19, r20)
			r20 = fma(r6, r19, r4)
			r4 = fma(r17, r19, r27)
			K[17] = (0.0 - r13)
			K[15] = (r14 * r28)
			r27 = (r28 * r2)
			r19 = (r21 * r2)
			K[21] = (r14 * r2)
			r2 = (r21 * r15)
			K[30] = (r14 * r21)
			r21 = (r28 * r15)
			K[18] = (r14 * r15)
			K[20] = fma(r13, r27, r2)
			r14 = (0.0 - r21)
			K[25] = fma(r13, r19, r14)
			K[26] = fma(r13, r2, r27)
			r27 = (0.0 - r19)
			K[11] = fma(r13, r21, r27)
			r13 = (r5 * D[4][1])
			r21 = (r5 * D[5][1])
			r27 = (r5 * D[6][1])
			r5 = fma(r20, D[4][2], r13)
			r13 = fma(r20, D[5][2], r21)
			r21 = fma(r20, D[6][2], r27)
			r20 = fma(r4, D[4][3], r5)
			r5 = fma(r4, D[5][3], r13)
			K[13] = (r20 + D[4][4])
			K[16] = (r5 + D[5][4])
			r5 = fma(r4, D[6][3], r21)
			K[19] = (r5 + D[6][4])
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
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[9] * r6)
			r6 = (K[8] * r8)
			r8 = (K[24] * r7)
			r7 = (r6 * K[17])
			r9 = (r6 * K[15])
			r10 = fma(r5, K[21], r7)
			r7 = (r6 * K[30])
			r11 = (0.0 * r6)
			r6 = fma(r5, K[20], r9)
			r9 = fma(K[18], r8, r10)
			r10 = fma(0.0, r5, r11)
			r11 = fma(r5, K[25], r7)
			r7 = fma(K[11], r8, r6)
			r6 = (0.0 + r9)
			r9 = fma(K[26], r8, r11)
			r11 = (0.0 + r7)
			r7 = (r6 * K[29])
			r5 = fma(0.0, r8, r10)
			r10 = (r6 * K[28])
			r8 = fma(r11, K[23], r7)
			r7 = (0.0 + r9)
			r9 = (r6 * K[27])
			r6 = fma(r11, K[7], r10)
			r10 = (r5 + 1.0)
			r5 = fma(r7, K[22], r8)
			r8 = fma(r11, K[12], r9)
			r11 = fma(r7, K[14], r6)
			r6 = fma(K[13], r10, r5)
			r5 = fma(r7, K[10], r8)
			r8 = fma(K[16], r10, r11)
			r11 = (r6 * W[11][1])
			r7 = (r6 * W[9][1])
			r9 = (r6 * W[8][1])
			r12 = (r6 * W[10][1])
			r6 = fma(K[19], r10, r5)
			r10 = fma(r8, W[11][2], r11)
			r11 = fma(r8, W[9][2], r7)
			r7 = fma(r8, W[8][2], r9)
			r9 = fma(r8, W[10][2], r12)
			r12 = fma(r6, W[11][3], r10)
			r10 = fma(r6, W[9][3], r11)
			r11 = fma(r6, W[8][3], r7)
			r7 = fma(r6, W[10][3], r9)
			r9 = (r12 + W[11][4])
			r12 = (r10 + W[9][4])
			r10 = (r11 + W[8][4])
			r11 = (r7 + W[10][4])
			r4 = r10
			r2 = r12
			r1 = r11
			r3 = r9
		end
	end
	return r4, r2, r1, r3
end
return {pre = pre, vert = vert}

