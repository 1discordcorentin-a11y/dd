-- oink.industries
-- lua source: lua/zarev/vp/za0063/ew0063_muzzle__ring_omote.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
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
			r4 = A.ScaleAttr[1]
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[8][3], D[8][3], r6)
			r6 = fma(D[10][2], D[10][2], r2)
			r2 = A.RandomAttr[1]
			r8 = sqrt(r5)
			r9 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r9)
			r10 = fma(D[10][3], D[10][3], r6)
			r6 = sqrt(r10)
			r11 = (r8 > 0.0)
			r12 = (r7 > 0.0)
			r7 = (r6 > 0.0)
			r6 = r8
			if r11 then
				r8 = rsq(r5)
				r6 = r8
			end
			r8 = mn(0.0, r2)
			r5 = r6
			if r12 then
				r6 = rsq(r9)
				r9 = r6
			else
				r9 = 0
			end
			r6 = r9
			if (not r11) then
				r5 = 0
			end
			K[29] = r5
			if r7 then
				r13 = rsq(r10)
				r10 = r13
			else
				r10 = 0
			end
			r13 = (r8 + (-0.0))
			r8 = clamp(r13, 0.0, 1.0)
			r13 = r10
			if r11 then
				r14 = (r5 * D[8][1])
				r15 = r14
			else
				r15 = 0
			end
			K[25] = r15
			if r11 then
				r15 = (r5 * D[9][1])
				K[8] = r15
			else
				K[8] = 0
			end
			if r12 then
				r15 = (r9 * D[8][2])
				r14 = r15
			else
				r14 = 0
			end
			K[26] = r14
			if r12 then
				r14 = (r9 * D[9][2])
				r15 = r14
			else
				r15 = 0
			end
			K[10] = r15
			if r11 then
				r15 = (r5 * D[10][1])
				K[29] = r15
			end
			r15 = (r8 + r4)
			if r12 then
				r4 = (r9 * D[10][2])
				r6 = r4
			end
			K[30] = r6
			if (not r11) then
				K[25] = 0
			end
			if (not r12) then
				K[30] = 0
			end
			if (not r12) then
				K[10] = 0
			end
			if (not r12) then
				K[26] = 0
			end
			if r7 then
				r12 = (r10 * D[8][3])
				r11 = r12
			else
				r11 = 0
			end
			K[28] = r11
			if r7 then
				r11 = (r10 * D[9][3])
				r12 = r11
			else
				r12 = 0
			end
			K[13] = r12
			if r7 then
				r12 = (r10 * D[10][3])
				r13 = r12
			end
			K[15] = r13
			if (not r7) then
				K[15] = 0
			end
			if (not r7) then
				K[13] = 0
			end
			if (not r7) then
				K[28] = 0
			end
			r7 = (1.0 / r3)
			r3 = (r1 * r7)
			r7 = A.RandomAttr[2]
			r13 = A.RandomAttr[3]
			r12 = (r2 * 2.0)
			r10 = (r2 + r7)
			r11 = floor(r12)
			r12 = (r7 + r13)
			r6 = (r2 + r13)
			r4 = fma(r10, 0.5, (-0.5))
			r10 = fma(r12, 0.5, (-0.5))
			r12 = fma(r6, 0.5, (-0.5))
			r6 = (r7 * 2.0)
			r9 = floor(r6)
			r6 = (r11 < 0.0)
			r8 = (r6 and 1.0 or 0.0)
			r6 = (r13 * 2.0)
			r5 = (r11 > 0.0)
			r11 = (r5 and 1.0 or 0.0)
			r5 = floor(r6)
			r6 = (r3 + (-0.18000000715255737))
			r14 = (0.0 - r8)
			r8 = (r14 + r11)
			r11 = (r3 + 0)
			r14 = (r3 + (-0.40000000596046448))
			r16 = fma(3.0454549087473204, r6, 2.9700000286102295)
			r17 = fma(r11, 10.944444168497027, 1)
			r18 = (r9 < 0.0)
			r19 = (r18 and 1.0 or 0.0)
			r18 = fma(r11, 7.1666661699613137, 0)
			r20 = (r9 > 0.0)
			r9 = (r20 and 1.0 or 0.0)
			r20 = fma(3.4090909275634229, r6, 1.2899999618530273)
			r21 = fma(3.0454549087473204, r6, 2.9700000286102295)
			r6 = fma(r11, 10.944444168497027, 1)
			r11 = (r5 < 0.0)
			r22 = (r11 and 1.0 or 0.0)
			r11 = fma((-0.49999992549419331), r14, 2.0399999618530273)
			r23 = (r5 > 0.0)
			r5 = (r23 and 1.0 or 0.0)
			r23 = fma(1.283332916928658, r14, 3.6400001049041748)
			r24 = fma(1.283332916928658, r14, 3.6400001049041748)
			r14 = (r3 >= 0)
			r25 = (r14 and 1.0 or 0.0)
			r14 = (0.0 - r19)
			r19 = (r14 + r9)
			r9 = (r3 >= 0.18000000715255737)
			r14 = (r9 and 1.0 or 0.0)
			r9 = (r12 * 0)
			r12 = (0.0 - r22)
			r22 = (r12 + r5)
			r12 = fma(r25, (-1), 1)
			r5 = (r10 * 0)
			r10 = fma(r25, 0, 0)
			r26 = fma(r25, (-1), 1)
			r27 = (0.0 - r14)
			r28 = fma(r25, r27, r25)
			r27 = fma(r9, 2.0, 0)
			r9 = (r3 >= 0.40000000596046448)
			r25 = (r9 and 1.0 or 0.0)
			r9 = (r4 * 0)
			r4 = (r19 * 0)
			r19 = fma(r18, r28, r10)
			r10 = fma(r6, r28, r26)
			r26 = A.ScaleAttr[2]
			r6 = fma(r17, r28, r12)
			r12 = A.InitRotateAttr[1]
			r17 = A.InitRotateAttr[2]
			r28 = A.InitRotateAttr[3]
			r18 = (0.0 - r25)
			r29 = fma(r14, r18, r14)
			r14 = (r3 >= 1)
			r3 = (r14 and 1.0 or 0.0)
			r14 = (r8 * 0)
			r8 = fma(r9, 2.0, 0)
			r9 = (r22 * 0)
			r22 = fma(r16, r29, r6)
			r16 = A.ScaleAttr[3]
			r6 = fma(r20, r29, r19)
			r20 = (0.0 - r3)
			r19 = fma(r25, r20, r25)
			r25 = fma(r21, r29, r10)
			r21 = A.ScaleAttr[4]
			r10 = (r8 * r4)
			r29 = fma(r5, 2.0, 0)
			r5 = fma(r23, r19, r22)
			r22 = fma(r11, r19, r6)
			r6 = fma(r24, r19, r25)
			r24 = A.LocalVecAttr[1]
			r25 = A.LocalVecAttr[2]
			r19 = A.LocalVecAttr[3]
			r11 = (r1 + D[2][4])
			r23 = fma(r10, (-2.0), r8)
			r10 = A.LocalPosAttr[1]
			r8 = A.LocalPosAttr[2]
			r20 = A.LocalPosAttr[3]
			r18 = (r29 * r9)
			r30 = (r4 * r12)
			r4 = (r27 * r14)
			r31 = (r9 * r17)
			r9 = (r14 * r28)
			r14 = fma(r18, (-2.0), r29)
			r29 = fma(r30, (-2.0), r12)
			r12 = fma(r4, (-2.0), r27)
			r4 = fma(r31, (-2.0), r17)
			r31 = fma(r9, (-2.0), r28)
			r9 = fma(r3, 4.4099998474121094, r5)
			r5 = fma(r3, 1.7400000095367432, r22)
			r22 = fma(r3, 4.4099998474121094, r6)
			r6 = (r2 + (-0.5))
			r2 = (r13 + (-0.5))
			r13 = (r7 + (-0.5))
			r7 = (r11 * (-0.074000599547213899))
			r3 = exp2(r7)
			r7 = fma((-19.495720694526682), r3, 19.495720694526682)
			r3 = (0.0 - r7)
			r7 = (r11 + r3)
			r3 = (r7 * 19.999995231629555)
			r7 = (r3 * 0)
			r3 = (r7 * 0)
			r28 = (r7 * (-1))
			r17 = (r7 * 0)
			r7 = (r11 * (-0.074000599547213899))
			r11 = exp2(r7)
			r7 = fma(r11, (-19.999995231629555), 19.999995231629555)
			r11 = fma(r6, 0, r29)
			r29 = fma(r13, 0, r4)
			r13 = fma(r2, 0, r31)
			r2 = fma(r7, r24, r3)
			r3 = (r22 * r16)
			r22 = fma(r7, r25, r28)
			r28 = fma(r23, r1, r11)
			r11 = fma(r14, r1, r29)
			r14 = fma(r12, r1, r13)
			r13 = fma(r2, r21, r10)
			r2 = fma(r7, r19, r17)
			K[34] = (r3 * D[3][4])
			r3 = (r15 * r9)
			r9 = (r5 * r26)
			r5 = cos(r28)
			r26 = fma(r22, r21, r8)
			r22 = sin(r11)
			r8 = cos(r11)
			r11 = (r13 * D[6][1])
			r15 = sin(r28)
			r28 = (r13 * D[5][1])
			r19 = cos(r14)
			r7 = (r13 * D[4][1])
			r13 = sin(r14)
			K[11] = (r9 * D[3][3])
			r9 = fma(r2, r21, r20)
			K[17] = (r3 * D[3][2])
			r3 = fma(r26, D[6][2], r11)
			r11 = fma(r26, D[5][2], r28)
			r28 = fma(r26, D[4][2], r7)
			r26 = (r5 * r22)
			r7 = (r15 * r8)
			r21 = fma(r9, D[4][3], r28)
			K[27] = (r19 * r5)
			r28 = (r5 * r8)
			K[21] = (r19 * r15)
			K[22] = (r19 * r8)
			r8 = (r15 * r22)
			K[24] = (0.0 - r13)
			r15 = (0.0 - r26)
			K[7] = fma(r13, r7, r15)
			r15 = (0.0 - r7)
			K[33] = fma(r13, r26, r15)
			r26 = fma(r9, D[5][3], r11)
			K[31] = (r21 + D[4][4])
			K[32] = (r19 * r22)
			K[12] = fma(r13, r28, r8)
			K[9] = (r26 + D[5][4])
			r26 = (0.0 - W[17][1])
			r22 = (K[31] + r26)
			r26 = fma(r9, D[6][3], r3)
			K[14] = fma(r13, r8, r28)
			r28 = (0.0 - W[17][2])
			r8 = (K[9] + r28)
			r28 = (r22 * r22)
			K[18] = (r26 + D[6][4])
			r26 = fma(r8, r8, r28)
			r8 = (0.0 - W[17][3])
			r28 = (K[18] + r8)
			r8 = fma(r28, r28, r26)
			r28 = sqrt(r8)
			r8 = mn(r28, 3)
			K[20] = (r8 * 0.33333333333333331)
			K[19] = (0.0 - K[31])
			K[23] = (0.0 - K[9])
			K[16] = (0.0 - K[18])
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
			r3 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[11] * r5)
			r5 = (K[34] * r7)
			r7 = (K[17] * r8)
			r8 = (r6 * K[24])
			r9 = (r6 * K[27])
			r10 = fma(r7, K[22], r8)
			r8 = (r6 * K[21])
			r11 = fma(r7, K[12], r9)
			r9 = fma(K[32], r5, r10)
			r10 = fma(r7, K[7], r8)
			r8 = fma(K[33], r5, r11)
			r11 = (0.0 + r9)
			r9 = (0.0 * r6)
			r6 = fma(K[14], r5, r10)
			r10 = (0.0 + r8)
			r8 = (r11 * K[25])
			r12 = fma(0.0, r7, r9)
			r7 = (r11 * K[8])
			r9 = (0.0 + r6)
			r6 = fma(r10, K[26], r8)
			r8 = fma(0.0, r5, r12)
			r5 = (r11 * K[29])
			r11 = fma(r10, K[10], r7)
			r7 = fma(r9, K[28], r6)
			r6 = (r8 + 1.0)
			r8 = fma(r10, K[30], r5)
			r10 = fma(r9, K[13], r11)
			r11 = fma(K[31], r6, r7)
			r7 = fma(r9, K[15], r8)
			r8 = fma(K[9], r6, r10)
			r10 = (K[19] + r11)
			r11 = fma(K[18], r6, r7)
			r7 = (K[23] + r8)
			r8 = fma(K[20], r10, K[31])
			r10 = (K[16] + r11)
			r11 = fma(K[20], r7, K[9])
			r7 = (r8 * W[0][1])
			r6 = (r8 * W[2][1])
			r9 = fma(K[20], r10, K[18])
			r10 = (r8 * W[1][1])
			r5 = fma(r11, W[0][2], r7)
			r7 = (r8 * W[8][1])
			r12 = fma(r11, W[1][2], r10)
			r10 = fma(r11, W[2][2], r6)
			r6 = fma(r9, W[0][3], r5)
			r5 = (r8 * W[3][1])
			r13 = fma(r11, W[8][2], r7)
			r7 = fma(r9, W[1][3], r12)
			r12 = fma(r9, W[2][3], r10)
			r10 = (r6 + W[0][4])
			r6 = fma(r11, W[3][2], r5)
			r5 = fma(r9, W[8][3], r13)
			r13 = (r7 + W[1][4])
			r7 = (r12 + W[2][4])
			r12 = (r10 * W[7][1])
			r14 = fma(r9, W[3][3], r6)
			r6 = (r10 * W[6][1])
			r10 = (r5 + W[8][4])
			r5 = (r7 + 0.20000000298023224)
			r2 = r10
			r10 = fma(r13, W[7][2], r12)
			r12 = (r14 + W[3][4])
			r14 = fma(r13, W[6][2], r6)
			r6 = (r8 * W[11][1])
			r13 = (r8 * W[9][1])
			r8 = fma(r5, W[7][3], r10)
			r10 = fma(r5, W[6][3], r14)
			r14 = fma(r11, W[11][2], r6)
			r6 = fma(r11, W[9][2], r13)
			r11 = fma(r12, W[7][4], r8)
			r8 = (1.0 / r11)
			r11 = fma(r12, W[6][4], r10)
			r10 = fma(r9, W[11][3], r14)
			r14 = fma(r9, W[9][3], r6)
			r9 = (r10 + W[11][4])
			r10 = (r14 + W[9][4])
			r3 = r9
			r14 = (r11 * r8)
			r4 = r10
			r10 = (r9 * r14)
			r1 = r10
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

