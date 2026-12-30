-- oink.industries
-- lua source: lua/zarev/vp/za0087/ew0087_bullet__lightning_branch_02.lua
local H = ...
local abs = H.abs
local bnot = H.bnot
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local mx = H.mx
local sin = H.sin
local sqrt = H.sqrt
local tobit = H.tobit
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36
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
			r2 = A.ScaleAttr[1]
			r5 = mn(0.0, r4)
			r6 = (r5 + (-0.0))
			r5 = clamp(r6, 0.0, 1.0)
			r6 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.RandomAttr[2]
			r2 = A.RandomAttr[3]
			r7 = A.ScaleAttr[4]
			r8 = A.LocalVecAttr[1]
			r9 = A.LocalVecAttr[2]
			r10 = A.LocalVecAttr[3]
			r11 = A.LocalPosAttr[1]
			r12 = A.LocalPosAttr[2]
			r13 = A.LocalPosAttr[3]
			r14 = A.EmtMat2Attr[1]
			r15 = A.EmtMat2Attr[2]
			r16 = A.EmtMat2Attr[3]
			r17 = A.EmtMat2Attr[4]
			r18 = (r4 + r5)
			r19 = (r1 + D[2][4])
			r20 = (r5 + r2)
			r21 = (r4 + r2)
			r22 = fma(r18, 0.5, (-0.5))
			r18 = fma(r20, 0.5, (-0.5))
			r20 = fma(r21, 0.5, (-0.5))
			r21 = A.EmtMat0Attr[1]
			r23 = A.EmtMat0Attr[2]
			r24 = A.EmtMat0Attr[3]
			r25 = A.EmtMat0Attr[4]
			r26 = (r4 * 2.0)
			r27 = floor(r26)
			r26 = (r19 * (-3.3219280733895316))
			r28 = exp2(r26)
			r26 = fma((-0.43429447842558044), r28, 0.43429447842558044)
			r28 = (0.0 - r26)
			r26 = (r19 + r28)
			r28 = (r26 * 1.1111111129507607)
			r26 = (r28 * 0)
			r28 = (r26 * 0)
			r29 = (r26 * (-1))
			r30 = (r26 * 0)
			r26 = (r19 * (-3.3219280733895316))
			r19 = exp2(r26)
			r26 = fma(r19, (-1.1111111129507607), 1.1111111129507607)
			r19 = fma(r26, r8, r28)
			r28 = fma(r26, r9, r29)
			r29 = (r2 * 2.0)
			r9 = fma(r26, r10, r30)
			r26 = (r3 + 0)
			r10 = floor(r29)
			r29 = (r27 > 0.0)
			r30 = (r29 and 1.0 or 0.0)
			r29 = fma(r19, r7, r11)
			r19 = fma(r28, r7, r12)
			r28 = (r5 * 2.0)
			r12 = fma(r9, r7, r13)
			r7 = fma(r26, 0, 1)
			r9 = (r27 < 0.0)
			r27 = (r9 and 1.0 or 0.0)
			r9 = floor(r28)
			r28 = (r29 * r14)
			r14 = (r29 * r21)
			r21 = (r20 * 0)
			r20 = (r10 > 0.0)
			r13 = (r20 and 1.0 or 0.0)
			r20 = fma(r19, r15, r28)
			r15 = fma(r19, r23, r14)
			r23 = (r10 < 0.0)
			r10 = (r23 and 1.0 or 0.0)
			r23 = (0.0 - r27)
			r27 = (r30 + r23)
			r30 = fma(r26, 0, 1)
			r23 = fma(r26, 0, 1)
			r26 = fma(r12, r24, r15)
			r15 = fma(r12, r16, r20)
			r20 = (0.0 - r10)
			r10 = (r13 + r20)
			r13 = (r9 > 0.0)
			r20 = (r13 and 1.0 or 0.0)
			r13 = (r18 * 0)
			r18 = (r9 < 0.0)
			r9 = (r18 and 1.0 or 0.0)
			K[17] = (r26 + r25)
			r26 = A.EmtMat1Attr[1]
			r25 = A.EmtMat1Attr[2]
			r18 = A.EmtMat1Attr[3]
			r16 = A.EmtMat1Attr[4]
			K[7] = (r15 + r17)
			r17 = (r3 >= 0)
			r15 = (r17 and 1.0 or 0.0)
			r17 = (0.0 - r9)
			r9 = (r20 + r17)
			r20 = r27
			r17 = A.InitRotateAttr[1]
			r24 = A.InitRotateAttr[2]
			r14 = A.InitRotateAttr[3]
			r28 = (0.0 - K[17])
			r11 = (r28 + W[17][1])
			r28 = (r3 >= 0.070000000298023224)
			r3 = (r28 and 1.0 or 0.0)
			r28 = fma(r15, (-1), 1)
			r8 = fma(r15, (-1), 1)
			r31 = fma(r15, (-1), 1)
			r32 = (0.0 - K[7])
			r33 = (r32 + W[17][3])
			r32 = (r22 * 0)
			r22 = A.ScaleAttr[2]
			r34 = abs(r11)
			r35 = (r34 == 0.0)
			r34 = (0.0 - r3)
			r36 = fma(r15, r34, r15)
			r15 = (r9 * 1)
			r9 = (r27 * 1)
			r27 = (r10 * 0)
			r10 = fma(r32, 2.0, 0)
			r32 = (r29 * r26)
			r29 = fma(r7, r36, r28)
			r7 = fma(r13, 2.0, 0)
			r13 = fma(r21, 2.0, 0)
			r21 = fma(r19, r25, r32)
			r32 = fma(r3, 1, r29)
			r29 = abs(r33)
			r25 = (r29 == 0.0)
			r29 = (r25 and r35)
			r25 = (r10 * r15)
			r19 = (r15 * r17)
			r15 = fma(r30, r36, r8)
			r8 = fma(r12, r18, r21)
			r21 = A.ScaleAttr[3]
			r18 = (r6 * r32)
			r6 = (r13 * r9)
			r32 = (r7 * r27)
			r12 = (r27 * r24)
			r27 = fma(r19, (-2.0), r17)
			r17 = (r9 * r14)
			r9 = fma(r3, 1, r15)
			r15 = fma(r6, (-2.0), r13)
			K[13] = (r8 + r16)
			r8 = f2i(r9)
			r16 = ((r29 and tobit(-1) or 0))
			if r29 then
				r6 = (0.0 - K[7])
				r13 = (0.0 - W[17][3])
				r19 = (r6 < r13)
				r13 = ((r19 and tobit(-1) or 0))
			else
				r13 = (-1)
			end
			r19 = (0.0 - W[17][1])
			r6 = (K[17] + r19)
			r19 = (0.0 - K[17])
			r30 = (0.0 - W[17][1])
			r28 = (r19 > r30)
			r19 = (r28 and r29)
			r28 = fma(r12, (-2.0), r24)
			r24 = fma(r17, (-2.0), r14)
			r14 = (r9 * r22)
			r22 = (r4 + (-0.5))
			r4 = (r5 + (-0.5))
			r5 = abs(r33)
			r9 = (r5 == 0.0)
			r5 = (((r9 and tobit(-1) or 0)) == 0)
			r17 = (((r9 and tobit(-1) or 0)) < 0)
			r9 = fma(r23, r36, r31)
			r23 = (r2 + (-0.5))
			r2 = (0.0 - W[17][2])
			r36 = (K[13] + r2)
			r2 = (r6 * r6)
			r6 = fma(r32, (-2.0), r7)
			r32 = f2i(r6)
			if r29 then
				r7 = bnot(r13)
				r13 = (((r7 ~= 0)) and 0.0 or 3.1415927410125732)
				r20 = r13
			end
			r13 = fma(r22, 0, r27)
			r27 = fma(r4, 0, r28)
			r28 = fma(r3, 1, r9)
			r9 = fma(r25, (-2.0), r10)
			r25 = fma(r23, 0, r24)
			r23 = f2i(r20)
			r24 = r25
			if r29 then
				r10 = (0.0 - r20)
				r20 = (r10 + (-0.0))
				r8 = f2i(r20)
			end
			r20 = fma(r36, r36, r2)
			r2 = (0.0 - W[17][3])
			r36 = (K[7] + r2)
			r2 = fma(r6, r1, r27)
			r6 = (r28 * r21)
			r21 = fma(r9, r1, r13)
			if r19 then
				r23 = r8
			end
			r8 = fma(r15, r1, r25)
			r15 = fma(r36, r36, r20)
			if r29 then
				r32 = r23
			end
			r23 = (not r5)
			r5 = (r17 or r23)
			r23 = (r35 and r5)
			r5 = r32
			r35 = i2f(r32)
			if (not r23) then
				r23 = abs(r11)
				r32 = (r23 == i2f(2139095040))
				r23 = abs(r33)
				r17 = (r23 == i2f(2139095040))
				r23 = (((r17 and tobit(-1) or 0)) == 0)
				r29 = (((r17 and tobit(-1) or 0)) < 0)
				r17 = abs(r33)
				r20 = (r17 == i2f(2139095040))
				r17 = (r20 and r32)
				if r17 then
					r20 = (0.0 - K[7])
					r36 = (0.0 - W[17][3])
					r1 = (r20 < r36)
					r16 = ((r1 and tobit(-1) or 0))
				end
				if r17 then
					r5 = 1061752795
				end
				r1 = (0.0 - K[17])
				r36 = (0.0 - W[17][1])
				r20 = (r1 > r36)
				r1 = (r20 and r17)
				r20 = i2f(r5)
				if r17 then
					r36 = bnot(r16)
					r16 = (((r36 ~= 0)) and i2f(r5) or 2.356194496154785)
					r20 = r16
				end
				r16 = r20
				if r17 then
					r17 = (0.0 - r20)
					r20 = (r17 + (-0.0))
					r24 = r20
				end
				if r1 then
					r16 = r24
				end
				r24 = (not r23)
				r23 = (r29 or r24)
				r24 = (r32 and r23)
				r35 = r16
				if (not r24) then
					r24 = abs(r33)
					r16 = abs(r11)
					r23 = mx(r24, r16)
					r24 = abs(r33)
					r16 = abs(r11)
					r32 = mn(r24, r16)
					r24 = (0.0 - K[7])
					r16 = (0.0 - W[17][3])
					r29 = (r24 < r16)
					r24 = (r23 >= 16.0)
					r16 = r23
					r1 = r32
					if r24 then
						r20 = (r23 * 0.0625)
						r16 = r20
					end
					if r24 then
						r24 = (r32 * 0.0625)
						r1 = r24
					end
					r24 = (1.0 / r16)
					r16 = abs(r11)
					r11 = abs(r33)
					r33 = (r16 > r11)
					r11 = (r24 * r1)
					r24 = (r11 * r11)
					r1 = (r24 + 11.3353882)
					r16 = fma(r24, (-0.8233629465103149), (-5.67486715))
					r32 = fma(r24, r1, 28.84246826171875)
					r1 = fma(r24, r16, (-6.565555095672607))
					r16 = fma(r24, r32, 19.696670532226562)
					r32 = (r24 * r1)
					r24 = (1.0 / r16)
					r16 = (r11 * r32)
					r32 = fma(r16, r24, r11)
					r16 = r32
					if r33 then
						r33 = (0.0 - r32)
						r32 = (r33 + 1.57079637)
						r16 = r32
					end
					r32 = (0.0 - K[17])
					r33 = (0.0 - W[17][1])
					r24 = (r32 > r33)
					r32 = r16
					if r29 then
						r29 = (0.0 - r16)
						r16 = (r29 + 3.14159274)
						r32 = r16
					end
					r35 = r32
					if r24 then
						r24 = (0.0 - r32)
						r32 = (r24 + (-0.0))
						r35 = r32
					end
				end
			end
			r32 = (0.0 - r35)
			r35 = (r2 + r32)
			r32 = sqrt(r15)
			K[12] = (r18 * D[3][2])
			r18 = sin(r21)
			r15 = cos(r21)
			K[9] = (r14 * D[3][3])
			r14 = cos(r8)
			r21 = sin(r8)
			K[14] = (r6 * D[3][4])
			r6 = cos(r35)
			r8 = sin(r35)
			r35 = mn(r32, 5)
			K[21] = (r14 * r18)
			K[19] = (0.0 - r21)
			K[10] = (r15 * r14)
			r32 = (r18 * r6)
			r2 = (r18 * r8)
			K[15] = (r14 * r6)
			r18 = (r15 * r6)
			r6 = (r15 * r8)
			K[20] = (r14 * r8)
			K[18] = (r35 * 0.20000000000000001)
			K[8] = fma(r21, r18, r2)
			r35 = (0.0 - r6)
			K[22] = fma(r21, r32, r35)
			r35 = (0.0 - r32)
			K[11] = fma(r21, r6, r35)
			K[16] = fma(r21, r2, r18)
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
			r3 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[12] * r6)
			r6 = (K[9] * r8)
			r8 = (K[14] * r7)
			r7 = (r6 * K[19])
			r9 = (r6 * K[10])
			r10 = fma(r5, K[15], r7)
			r7 = (r6 * K[21])
			r6 = fma(K[20], r8, r10)
			r10 = fma(r5, K[8], r9)
			r9 = fma(r5, K[22], r7)
			r5 = fma(K[18], r6, K[17])
			r6 = fma(K[11], r8, r10)
			r10 = fma(K[16], r8, r9)
			r9 = (r5 * W[11][1])
			r8 = (r5 * W[10][1])
			r7 = (r5 * W[8][1])
			r11 = fma(K[18], r6, K[13])
			r6 = (r5 * W[9][1])
			r5 = fma(K[18], r10, K[7])
			r10 = fma(r11, W[11][2], r9)
			r9 = fma(r11, W[10][2], r8)
			r8 = fma(r11, W[8][2], r7)
			r7 = fma(r11, W[9][2], r6)
			r11 = fma(r5, W[11][3], r10)
			r10 = fma(r5, W[10][3], r9)
			r9 = fma(r5, W[8][3], r8)
			r8 = fma(r5, W[9][3], r7)
			r5 = (r11 + W[11][4])
			r11 = (r10 + W[10][4])
			r10 = (r9 + W[8][4])
			r9 = (r8 + W[9][4])
			r2 = r10
			r4 = r9
			r1 = r11
			r3 = r5
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

